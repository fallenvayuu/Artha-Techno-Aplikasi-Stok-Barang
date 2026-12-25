import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:drift/drift.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../constants/app_constants.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../utils/file_storage.dart';
import 'notification_service.dart';

/// Status sinkronisasi cloud real-time.
class CloudSyncStatus {
  const CloudSyncStatus({
    this.available = false,
    this.syncing = false,
    this.lastSyncedAt,
    this.message = 'Belum terhubung ke cloud',
  });

  final bool available;
  final bool syncing;
  final DateTime? lastSyncedAt;
  final String message;

  CloudSyncStatus copyWith({
    bool? available,
    bool? syncing,
    DateTime? lastSyncedAt,
    String? message,
  }) {
    return CloudSyncStatus(
      available: available ?? this.available,
      syncing: syncing ?? this.syncing,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      message: message ?? this.message,
    );
  }
}

final cloudSyncStatusProvider =
    StateNotifierProvider<CloudSyncStatusNotifier, CloudSyncStatus>((ref) {
  return CloudSyncStatusNotifier();
});

class CloudSyncStatusNotifier extends StateNotifier<CloudSyncStatus> {
  CloudSyncStatusNotifier() : super(const CloudSyncStatus());

  void update(CloudSyncStatus next) {
    if (mounted) state = next;
  }
}

/// Callback saat data remote masuk (untuk invalidate provider UI).
typedef SyncRefreshCallback = void Function();

/// Provider tunggal CloudSyncService.
final cloudSyncServiceProvider = Provider<CloudSyncService>((ref) {
  final service = CloudSyncService(ref);
  ref.onDispose(service.dispose);
  return service;
});

/// Layanan sinkronisasi dua arah **Firebase Firestore <-> Drift SQLite**
/// (offline-first, gratis Spark plan, tanpa kartu kredit).
///
/// - Data barang, nomor seri, pengguna, dan riwayat transaksi otomatis sama di semua HP.
/// - Setiap transaksi baru dari HP lain memicu notifikasi pop-up heads-up ala WhatsApp
///   pada HP ini (selama aplikasi aktif atau berada di latar belakang).
class CloudSyncService {
  CloudSyncService(this._ref);
  final Ref _ref;

  static const String _prefDeviceId = 'cloud_sync_device_id';
  static const String _prefInitialPushDone = 'cloud_sync_initial_push_v2';
  static const String _prefAppliedTxIds = 'cloud_sync_applied_tx_ids';
  static const String _prefLastNotifiedTxMs = 'cloud_sync_last_notified_tx_ms';

  static const String _colUsers = 'users';
  static const String _colItems = 'items';
  static const String _colDeletedItems = 'deleted_items';
  static const String _colPhotos = 'item_photos';
  static const String _colSerials = 'serial_numbers';
  static const String _colTransactions = 'stock_transactions';

  bool _firebaseReady = false;
  bool _started = false;
  String _deviceId = '';
  int _lastNotifiedTxMs = 0;
  User? Function()? _getCurrentUser;
  SyncRefreshCallback? _onDataChanged;

  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>> _subs =
      [];

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  AppDatabase get _db => _ref.read(appDatabaseProvider);

  String get deviceId => _deviceId;
  bool get isReady => _firebaseReady;

  /// Inisialisasi Firebase Core secara aman (tidak crash pada widget test Windows).
  Future<void> initializeFirebase() async {
    if (kIsWeb || !Platform.isAndroid) return;
    if (_firebaseReady) return;
    try {
      await Firebase.initializeApp();
      _firestore.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      _firebaseReady = true;
      _setStatus(
        const CloudSyncStatus(
          available: true,
          syncing: false,
          message: 'Terhubung ke Firebase Cloud',
        ),
      );
    } catch (e) {
      debugPrint('Firebase init skipped/failed: $e');
      _setStatus(
        const CloudSyncStatus(
          available: false,
          syncing: false,
          message: 'Mode offline (Firebase belum aktif)',
        ),
      );
    }
  }

  /// Mulai listener real-time dan sinkronisasi awal dua arah.
  Future<void> start({
    required User? Function() getCurrentUser,
    required SyncRefreshCallback onDataChanged,
  }) async {
    _getCurrentUser = getCurrentUser;
    _onDataChanged = onDataChanged;

    if (!_firebaseReady) {
      await initializeFirebase();
    }
    if (!_firebaseReady || _started) return;
    _started = true;

    final prefs = await SharedPreferences.getInstance();
    var savedDevice = prefs.getString(_prefDeviceId);
    if (savedDevice == null || savedDevice.isEmpty) {
      savedDevice = const Uuid().v4();
      await prefs.setString(_prefDeviceId, savedDevice);
    }
    _deviceId = savedDevice;

    final savedLastNotified = prefs.getInt(_prefLastNotifiedTxMs);
    if (savedLastNotified == null) {
      // Saat instalasi pertama, tandai waktu sekarang agar riwayat lama tidak membanjiri notif.
      _lastNotifiedTxMs = DateTime.now().millisecondsSinceEpoch;
      await prefs.setInt(_prefLastNotifiedTxMs, _lastNotifiedTxMs);
    } else {
      _lastNotifiedTxMs = savedLastNotified;
    }

    final initialPushDone = prefs.getBool(_prefInitialPushDone) ?? false;
    if (!initialPushDone) {
      await pushAllLocalData();
      await prefs.setBool(_prefInitialPushDone, true);
    }

    _attachListeners();
  }

  /// Dorong seluruh data lokal ke Firestore (aman, idempoten, tanpa duplikat).
  Future<void> pushAllLocalData() async {
    if (!_firebaseReady) return;
    _setStatus(
      const CloudSyncStatus(
        available: true,
        syncing: true,
        message: 'Mengunggah data lokal ke cloud...',
      ),
    );
    try {
      final users = await _db.select(_db.users).get();
      for (final u in users) {
        await pushUser(u);
      }

      final items = await _db.select(_db.items).get();
      final itemsById = <int, Item>{};
      for (final item in items) {
        itemsById[item.id] = item;
        await pushItem(item);
      }

      final serials = await _db.select(_db.serialNumbers).get();
      for (final sn in serials) {
        final item = itemsById[sn.itemId];
        if (item != null) {
          await _pushSingleSerial(item.barcode, sn);
        }
      }

      final txs = await _db.select(_db.stockTransactions).get();
      final usersById = {for (final u in users) u.id: u};
      for (final tx in txs) {
        final item = itemsById[tx.itemId];
        final user = usersById[tx.userId];
        if (item != null && user != null) {
          await pushTransaction(tx: tx, item: item, user: user);
        }
      }

      _setStatus(
        CloudSyncStatus(
          available: true,
          syncing: false,
          lastSyncedAt: DateTime.now(),
          message: 'Tersinkron dengan cloud',
        ),
      );
    } catch (e) {
      debugPrint('pushAllLocalData error: $e');
      _setStatus(
        const CloudSyncStatus(
          available: true,
          syncing: false,
          message: 'Menunggu koneksi internet...',
        ),
      );
    }
  }

  /// Tarik & sinkronkan ulang secara manual dari Pengaturan.
  Future<void> syncNow() async {
    if (!_firebaseReady) {
      await initializeFirebase();
    }
    if (!_firebaseReady) return;
    _setStatus(
      const CloudSyncStatus(
        available: true,
        syncing: true,
        message: 'Menyinkronkan data...',
      ),
    );
    try {
      // Tarik penanda barang terhapus DULU sebelum push lokal agar barang yang
      // sudah dihapus di HP lain tidak ikut terunggah kembali.
      final deletedSnap = await _firestore.collection(_colDeletedItems).get();
      for (final doc in deletedSnap.docs) {
        final barcode = (doc.data()['itemBarcode'] ?? '').toString().trim();
        if (barcode.isNotEmpty) {
          await _ref.read(itemDaoProvider).deleteItemByBarcode(barcode);
        }
      }

      await pushAllLocalData();

      final userSnap = await _firestore.collection(_colUsers).get();
      for (final doc in userSnap.docs) {
        await _applyRemoteUser(doc.data());
      }

      final itemSnap = await _firestore.collection(_colItems).get();
      for (final doc in itemSnap.docs) {
        await _applyRemoteItem(doc.data());
      }

      final photoSnap = await _firestore.collection(_colPhotos).get();
      for (final doc in photoSnap.docs) {
        await _applyRemotePhoto(doc.data());
      }

      final snSnap = await _firestore.collection(_colSerials).get();
      for (final doc in snSnap.docs) {
        await _applyRemoteSerial(doc.data());
      }

      final txSnap = await _firestore
          .collection(_colTransactions)
          .orderBy('createdAtMs')
          .get();
      for (final doc in txSnap.docs) {
        await _applyRemoteTransaction(
          doc.id,
          doc.data(),
          notifyIfNew: false,
        );
      }

      await _refreshWarrantyReminders();
      _onDataChanged?.call();

      _setStatus(
        CloudSyncStatus(
          available: true,
          syncing: false,
          lastSyncedAt: DateTime.now(),
          message: 'Sinkronisasi selesai',
        ),
      );
    } catch (e) {
      debugPrint('syncNow error: $e');
      _setStatus(
        const CloudSyncStatus(
          available: true,
          syncing: false,
          message: 'Gagal sinkron (cek koneksi internet)',
        ),
      );
    }
  }

  void _attachListeners() {
    // 1. Users
    _subs.add(
      _firestore.collection(_colUsers).snapshots().listen(
        (snapshot) async {
          bool changed = false;
          for (final change in snapshot.docChanges) {
            if (change.type == DocumentChangeType.removed) continue;
            final data = change.doc.data();
            if (data == null || data['deviceId'] == _deviceId) continue;
            await _applyRemoteUser(data);
            changed = true;
          }
          if (changed) {
            _touchSynced();
            _onDataChanged?.call();
          }
        },
        onError: (e) => debugPrint('Users sync error: $e'),
      ),
    );

    // 2. Items (tambah, ubah, dan hapus dari HP lain)
    _subs.add(
      _firestore.collection(_colItems).snapshots().listen(
        (snapshot) async {
          bool changed = false;
          for (final change in snapshot.docChanges) {
            final data = change.doc.data();
            if (change.type == DocumentChangeType.removed) {
              final barcode = (data?['barcode'] ?? '').toString().trim();
              if (barcode.isNotEmpty) {
                final deleted = await _ref
                    .read(itemDaoProvider)
                    .deleteItemByBarcode(barcode);
                if (deleted) changed = true;
              }
              continue;
            }
            if (data == null || data['deviceId'] == _deviceId) continue;
            await _applyRemoteItem(data);
            changed = true;
          }
          if (changed) {
            await _refreshWarrantyReminders();
            _touchSynced();
            _onDataChanged?.call();
          }
        },
        onError: (e) => debugPrint('Items sync error: $e'),
      ),
    );

    // 2.1 Deleted items tombstone (memastikan HP offline ikut menghapus saat kembali online)
    _subs.add(
      _firestore.collection(_colDeletedItems).snapshots().listen(
        (snapshot) async {
          bool changed = false;
          for (final change in snapshot.docChanges) {
            if (change.type == DocumentChangeType.removed) continue;
            final data = change.doc.data();
            if (data == null || data['deviceId'] == _deviceId) continue;
            final barcode = (data['itemBarcode'] ?? '').toString().trim();
            if (barcode.isEmpty) continue;
            final deleted =
                await _ref.read(itemDaoProvider).deleteItemByBarcode(barcode);
            if (deleted) changed = true;
          }
          if (changed) {
            await _refreshWarrantyReminders();
            _touchSynced();
            _onDataChanged?.call();
          }
        },
        onError: (e) => debugPrint('Deleted items sync error: $e'),
      ),
    );

    // 2.5 Item photos (Base64 JPEG terkompresi)
    _subs.add(
      _firestore.collection(_colPhotos).snapshots().listen(
        (snapshot) async {
          bool changed = false;
          for (final change in snapshot.docChanges) {
            if (change.type == DocumentChangeType.removed) continue;
            final data = change.doc.data();
            if (data == null || data['deviceId'] == _deviceId) continue;
            final updated = await _applyRemotePhoto(data);
            if (updated) changed = true;
          }
          if (changed) {
            _touchSynced();
            _onDataChanged?.call();
          }
        },
        onError: (e) => debugPrint('Photos sync error: $e'),
      ),
    );

    // 3. Serial numbers
    _subs.add(
      _firestore.collection(_colSerials).snapshots().listen(
        (snapshot) async {
          bool changed = false;
          for (final change in snapshot.docChanges) {
            if (change.type == DocumentChangeType.removed) continue;
            final data = change.doc.data();
            if (data == null || data['deviceId'] == _deviceId) continue;
            await _applyRemoteSerial(data);
            changed = true;
          }
          if (changed) {
            _touchSynced();
            _onDataChanged?.call();
          }
        },
        onError: (e) => debugPrint('Serials sync error: $e'),
      ),
    );

    // 4. Stock transactions + notifikasi pop-up real-time tanpa delay antar HP
    //    (aktif meskipun belum login PIN, layar terkunci/mati, atau baru bangun dari sleep).
    _subs.add(
      _firestore
          .collection(_colTransactions)
          .orderBy('createdAtMs')
          .snapshots()
          .listen(
        (snapshot) async {
          bool changed = false;
          for (final change in snapshot.docChanges) {
            if (change.type != DocumentChangeType.added) continue;
            final data = change.doc.data();
            if (data == null) continue;
            final fromOtherDevice = data['deviceId'] != _deviceId;
            if (!fromOtherDevice) continue;

            final createdAtMs = (data['createdAtMs'] as num?)?.toInt() ?? 0;
            final shouldNotify = createdAtMs > _lastNotifiedTxMs;

            final inserted = await _applyRemoteTransaction(
              change.doc.id,
              data,
              notifyIfNew: shouldNotify,
            );
            if (inserted) {
              changed = true;
              if (createdAtMs > _lastNotifiedTxMs) {
                _lastNotifiedTxMs = createdAtMs;
                final prefs = await SharedPreferences.getInstance();
                await prefs.setInt(_prefLastNotifiedTxMs, _lastNotifiedTxMs);
              }
            }
          }
          if (changed) {
            _touchSynced();
            _onDataChanged?.call();
          }
        },
        onError: (e) => debugPrint('Transactions sync error: $e'),
      ),
    );
  }

  /// Upload/update satu user ke Firestore.
  Future<void> pushUser(User user) async {
    if (!_firebaseReady) return;
    try {
      final docId = _userDocKey(user.name, user.role);
      await _firestore.collection(_colUsers).doc(docId).set(
        {
          'name': user.name,
          'role': user.role,
          'pinHash': user.pinHash,
          'isActive': user.isActive,
          'createdAtMs': user.createdAt.millisecondsSinceEpoch,
          'deviceId': _deviceId,
          'updatedAtMs': DateTime.now().millisecondsSinceEpoch,
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('pushUser error: $e');
    }
  }

  /// Upload/update satu barang ke Firestore.
  Future<void> pushItem(Item item, {bool allowClearPhoto = false}) async {
    if (!_firebaseReady) return;
    try {
      final docId = _docKey(item.barcode);
      // Hapus penanda deleted_items jika barcode yang sama didaftarkan ulang.
      try {
        await _firestore.collection(_colDeletedItems).doc(docId).delete();
      } catch (_) {}
      await _firestore.collection(_colItems).doc(docId).set(
        {
          'barcode': item.barcode,
          'name': item.name,
          'category': item.category,
          'brand': item.brand,
          'modelType': item.modelType,
          'specProcessor': item.specProcessor,
          'specRam': item.specRam,
          'specStorage': item.specStorage,
          'specOther': item.specOther,
          'condition': item.condition,
          'entryDateMs': item.entryDate.millisecondsSinceEpoch,
          'expiryDateMs': item.expiryDate?.millisecondsSinceEpoch,
          'purchasePrice': item.purchasePrice,
          'salePrice': item.salePrice,
          'stock': item.stock,
          'minStock': item.minStock,
          'supplier': item.supplier,
          'rackLocation': item.rackLocation,
          'notes': item.notes,
          'createdAtMs': item.createdAt.millisecondsSinceEpoch,
          'updatedAtMs': item.updatedAt.millisecondsSinceEpoch,
          'deviceId': _deviceId,
        },
        SetOptions(merge: true),
      );
      await pushItemPhoto(item, allowClear: allowClearPhoto);
    } catch (e) {
      debugPrint('pushItem error: $e');
    }
  }

  /// Menghapus barang beserta foto, nomor seri, dan transaksi terkait dari Firestore
  /// serta mencatat penanda `deleted_items` agar HP yang sedang offline ikut menghapus.
  Future<void> deleteItemRemote(String barcode) async {
    if (!_firebaseReady) return;
    final cleaned = barcode.trim();
    if (cleaned.isEmpty) return;

    try {
      final docId = _docKey(cleaned);

      await _firestore.collection(_colDeletedItems).doc(docId).set(
        {
          'itemBarcode': cleaned,
          'deletedAtMs': DateTime.now().millisecondsSinceEpoch,
          'deviceId': _deviceId,
        },
        SetOptions(merge: true),
      );

      await _firestore.collection(_colItems).doc(docId).delete();
      await _firestore.collection(_colPhotos).doc(docId).delete();

      final snSnap = await _firestore
          .collection(_colSerials)
          .where('itemBarcode', isEqualTo: cleaned)
          .get();
      for (final doc in snSnap.docs) {
        await doc.reference.delete();
      }

      final txSnap = await _firestore
          .collection(_colTransactions)
          .where('itemBarcode', isEqualTo: cleaned)
          .get();
      for (final doc in txSnap.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      debugPrint('deleteItemRemote error: $e');
    }
  }

  /// Kompres & upload foto barang ke koleksi `item_photos` (Base64 JPEG kecil).
  Future<void> pushItemPhoto(Item item, {bool allowClear = false}) async {
    if (!_firebaseReady) return;
    try {
      final docId = _docKey(item.barcode);
      final localPath = item.photoPath?.trim() ?? '';
      if (localPath.isEmpty) {
        if (!allowClear) return;
        await _firestore.collection(_colPhotos).doc(docId).set(
          {
            'itemBarcode': item.barcode,
            'photoBase64': '',
            'updatedAtMs': item.updatedAt.millisecondsSinceEpoch,
            'deviceId': _deviceId,
          },
          SetOptions(merge: true),
        );
        return;
      }

      final base64Data = await FileStorage.compressPhotoToBase64(localPath);
      if (base64Data == null || base64Data.isEmpty) return;

      await _firestore.collection(_colPhotos).doc(docId).set(
        {
          'itemBarcode': item.barcode,
          'photoBase64': base64Data,
          'updatedAtMs': item.updatedAt.millisecondsSinceEpoch,
          'deviceId': _deviceId,
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('pushItemPhoto error: $e');
    }
  }

  Future<bool> _applyRemotePhoto(Map<String, dynamic> data) async {
    final barcode = (data['itemBarcode'] ?? '').toString().trim();
    if (barcode.isEmpty) return false;

    final item = await (_db.select(_db.items)
          ..where((i) => i.barcode.equals(barcode)))
        .getSingleOrNull();
    if (item == null) return false;

    final base64Data = (data['photoBase64'] ?? '').toString();
    if (base64Data.isEmpty) {
      if (item.photoPath != null) {
        await (_db.update(_db.items)..where((i) => i.id.equals(item.id)))
            .write(const ItemsCompanion(photoPath: Value(null)));
        return true;
      }
      return false;
    }

    try {
      final bytes = base64Decode(base64Data);
      final versionMs = (data['updatedAtMs'] as num?)?.toInt();
      final savedPath = await FileStorage.saveItemPhotoBytes(
        bytes,
        barcode,
        versionMs: versionMs,
      );
      await (_db.update(_db.items)..where((i) => i.id.equals(item.id)))
          .write(ItemsCompanion(photoPath: Value(savedPath)));
      return true;
    } catch (e) {
      debugPrint('_applyRemotePhoto error: $e');
      return false;
    }
  }

  /// Upload seluruh nomor seri milik satu barang ke Firestore.
  Future<void> pushSerialNumbersForItem(int itemId) async {
    if (!_firebaseReady) return;
    try {
      final item = await (_db.select(_db.items)
            ..where((i) => i.id.equals(itemId)))
          .getSingleOrNull();
      if (item == null) return;
      final serials = await (_db.select(_db.serialNumbers)
            ..where((s) => s.itemId.equals(itemId)))
          .get();
      for (final sn in serials) {
        await _pushSingleSerial(item.barcode, sn);
      }
    } catch (e) {
      debugPrint('pushSerialNumbersForItem error: $e');
    }
  }

  Future<void> _pushSingleSerial(String barcode, SerialNumber sn) async {
    final docId = '${_docKey(barcode)}__${_docKey(sn.serialNumber)}';
    await _firestore.collection(_colSerials).doc(docId).set(
      {
        'itemBarcode': barcode,
        'serialNumber': sn.serialNumber,
        'status': sn.status,
        'dateInMs': sn.dateIn.millisecondsSinceEpoch,
        'dateOutMs': sn.dateOut?.millisecondsSinceEpoch,
        'notes': sn.notes,
        'deviceId': _deviceId,
        'updatedAtMs': DateTime.now().millisecondsSinceEpoch,
      },
      SetOptions(merge: true),
    );
  }

  /// Upload transaksi baru ke Firestore agar HP lain menerima data + pop-up notifikasi.
  Future<void> pushTransaction({
    required StockTransaction tx,
    required Item item,
    required User user,
  }) async {
    if (!_firebaseReady) return;
    try {
      final docId = _txDocKey(item.barcode, tx);
      await _firestore.collection(_colTransactions).doc(docId).set(
        {
          'itemBarcode': item.barcode,
          'itemName': item.name,
          'userName': user.name,
          'userRole': user.role,
          'type': tx.type,
          'quantity': tx.quantity,
          'stockBefore': tx.stockBefore,
          'stockAfter': tx.stockAfter,
          'transactionDateMs': tx.transactionDate.millisecondsSinceEpoch,
          'unitPrice': tx.unitPrice,
          'partyName': tx.partyName,
          'outReason': tx.outReason,
          'serialNumbersJson': tx.serialNumbersJson,
          'notes': tx.notes,
          'createdAtMs': tx.createdAt.millisecondsSinceEpoch,
          'deviceId': _deviceId,
        },
        SetOptions(merge: true),
      );
      await _markTxApplied(docId);
    } catch (e) {
      debugPrint('pushTransaction error: $e');
    }
  }

  Future<void> _applyRemoteUser(Map<String, dynamic> data) async {
    final name = (data['name'] ?? '').toString().trim();
    final role = (data['role'] ?? UserRole.karyawan.code).toString();
    final pinHash = (data['pinHash'] ?? '').toString();
    final isActive = data['isActive'] as bool? ?? true;
    if (name.isEmpty || pinHash.isEmpty) return;

    final existing = await (_db.select(_db.users)
          ..where((u) => u.name.equals(name) & u.role.equals(role)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.users).insert(
            UsersCompanion.insert(
              name: name,
              role: role,
              pinHash: pinHash,
              isActive: Value(isActive),
            ),
          );
    } else {
      await (_db.update(_db.users)..where((u) => u.id.equals(existing.id)))
          .write(
        UsersCompanion(
          pinHash: Value(pinHash),
          isActive: Value(isActive),
        ),
      );
    }
  }

  Future<void> _applyRemoteItem(Map<String, dynamic> data) async {
    final barcode = (data['barcode'] ?? '').toString().trim();
    final name = (data['name'] ?? '').toString().trim();
    if (barcode.isEmpty || name.isEmpty) return;

    final remoteUpdatedMs = (data['updatedAtMs'] as num?)?.toInt() ?? 0;
    final remoteUpdated =
        DateTime.fromMillisecondsSinceEpoch(remoteUpdatedMs > 0
            ? remoteUpdatedMs
            : DateTime.now().millisecondsSinceEpoch);

    final existing = await (_db.select(_db.items)
          ..where((i) => i.barcode.equals(barcode)))
        .getSingleOrNull();

    final entryDate = DateTime.fromMillisecondsSinceEpoch(
      (data['entryDateMs'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
    final expiryMs = (data['expiryDateMs'] as num?)?.toInt();
    final expiryDate =
        expiryMs != null ? DateTime.fromMillisecondsSinceEpoch(expiryMs) : null;

    if (existing == null) {
      await _db.into(_db.items).insert(
            ItemsCompanion.insert(
              barcode: barcode,
              name: name,
              category: (data['category'] ?? ItemCategory.aksesori.code)
                  .toString(),
              brand: Value((data['brand'] ?? '').toString()),
              modelType: Value((data['modelType'] ?? '').toString()),
              specProcessor: Value((data['specProcessor'] ?? '').toString()),
              specRam: Value((data['specRam'] ?? '').toString()),
              specStorage: Value((data['specStorage'] ?? '').toString()),
              specOther: Value((data['specOther'] ?? '').toString()),
              condition:
                  (data['condition'] ?? ItemCondition.baru.code).toString(),
              entryDate: entryDate,
              expiryDate: Value(expiryDate),
              purchasePrice:
                  Value((data['purchasePrice'] as num?)?.toInt() ?? 0),
              salePrice: Value((data['salePrice'] as num?)?.toInt() ?? 0),
              stock: Value((data['stock'] as num?)?.toInt() ?? 0),
              minStock: Value((data['minStock'] as num?)?.toInt() ?? 1),
              supplier: Value((data['supplier'] ?? '').toString()),
              rackLocation: Value((data['rackLocation'] ?? '').toString()),
              notes: Value((data['notes'] ?? '').toString()),
              updatedAt: Value(remoteUpdated),
            ),
          );
    } else if (remoteUpdated.isAfter(existing.updatedAt) ||
        remoteUpdated.isAtSameMomentAs(existing.updatedAt)) {
      await (_db.update(_db.items)..where((i) => i.id.equals(existing.id)))
          .write(
        ItemsCompanion(
          name: Value(name),
          category: Value((data['category'] ?? existing.category).toString()),
          brand: Value((data['brand'] ?? '').toString()),
          modelType: Value((data['modelType'] ?? '').toString()),
          specProcessor: Value((data['specProcessor'] ?? '').toString()),
          specRam: Value((data['specRam'] ?? '').toString()),
          specStorage: Value((data['specStorage'] ?? '').toString()),
          specOther: Value((data['specOther'] ?? '').toString()),
          condition:
              Value((data['condition'] ?? existing.condition).toString()),
          entryDate: Value(entryDate),
          expiryDate: Value(expiryDate),
          purchasePrice: Value(
            (data['purchasePrice'] as num?)?.toInt() ?? existing.purchasePrice,
          ),
          salePrice: Value(
            (data['salePrice'] as num?)?.toInt() ?? existing.salePrice,
          ),
          stock: Value((data['stock'] as num?)?.toInt() ?? existing.stock),
          minStock:
              Value((data['minStock'] as num?)?.toInt() ?? existing.minStock),
          supplier: Value((data['supplier'] ?? '').toString()),
          rackLocation: Value((data['rackLocation'] ?? '').toString()),
          notes: Value((data['notes'] ?? '').toString()),
          updatedAt: Value(remoteUpdated),
        ),
      );
    }
  }

  Future<void> _applyRemoteSerial(Map<String, dynamic> data) async {
    final barcode = (data['itemBarcode'] ?? '').toString().trim();
    final serialNumber = (data['serialNumber'] ?? '').toString().trim();
    if (barcode.isEmpty || serialNumber.isEmpty) return;

    final item = await (_db.select(_db.items)
          ..where((i) => i.barcode.equals(barcode)))
        .getSingleOrNull();
    if (item == null) return;

    final dateIn = DateTime.fromMillisecondsSinceEpoch(
      (data['dateInMs'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
    final dateOutMs = (data['dateOutMs'] as num?)?.toInt();
    final dateOut = dateOutMs != null
        ? DateTime.fromMillisecondsSinceEpoch(dateOutMs)
        : null;

    final existing = await (_db.select(_db.serialNumbers)
          ..where((s) =>
              s.itemId.equals(item.id) & s.serialNumber.equals(serialNumber)))
        .getSingleOrNull();

    if (existing == null) {
      await _db.into(_db.serialNumbers).insert(
            SerialNumbersCompanion.insert(
              itemId: item.id,
              serialNumber: serialNumber,
              status:
                  Value((data['status'] ?? SerialStatus.tersedia.code).toString()),
              dateIn: dateIn,
              dateOut: Value(dateOut),
              notes: Value((data['notes'] ?? '').toString()),
            ),
          );
    } else {
      await (_db.update(_db.serialNumbers)
            ..where((s) => s.id.equals(existing.id)))
          .write(
        SerialNumbersCompanion(
          status:
              Value((data['status'] ?? existing.status).toString()),
          dateOut: Value(dateOut),
          notes: Value((data['notes'] ?? existing.notes).toString()),
        ),
      );
    }
  }

  Future<bool> _applyRemoteTransaction(
    String remoteDocId,
    Map<String, dynamic> data, {
    required bool notifyIfNew,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final applied = (prefs.getStringList(_prefAppliedTxIds) ?? []).toSet();
    if (applied.contains(remoteDocId)) return false;

    final barcode = (data['itemBarcode'] ?? '').toString().trim();
    if (barcode.isEmpty) return false;

    // Pastikan item sudah ada lokal (ambil dari Firestore jika belum).
    var item = await (_db.select(_db.items)
          ..where((i) => i.barcode.equals(barcode)))
        .getSingleOrNull();
    if (item == null) {
      final itemDoc =
          await _firestore.collection(_colItems).doc(_docKey(barcode)).get();
      if (itemDoc.data() != null) {
        await _applyRemoteItem(itemDoc.data()!);
        item = await (_db.select(_db.items)
              ..where((i) => i.barcode.equals(barcode)))
            .getSingleOrNull();
      }
    }
    if (item == null) return false;

    // Pastikan user pengirim ada lokal.
    final userName = (data['userName'] ?? 'Pengguna').toString();
    final userRole = (data['userRole'] ?? UserRole.karyawan.code).toString();
    var user = await (_db.select(_db.users)
          ..where((u) => u.name.equals(userName)))
        .getSingleOrNull();
    if (user == null) {
      final allUsers = await _db.select(_db.users).get();
      user = allUsers.isNotEmpty ? allUsers.first : null;
    }
    if (user == null) return false;

    final typeCode = (data['type'] ?? TransactionType.masuk.code).toString();
    final type = TransactionType.fromCode(typeCode);
    final qty = (data['quantity'] as num?)?.toInt() ?? 0;
    final stockBefore = (data['stockBefore'] as num?)?.toInt() ?? 0;
    final stockAfter = (data['stockAfter'] as num?)?.toInt() ?? item.stock;
    final unitPrice = (data['unitPrice'] as num?)?.toInt() ?? 0;
    final partyName = (data['partyName'] ?? '').toString();
    final outReason = data['outReason']?.toString();
    final notes = (data['notes'] ?? '').toString();
    final txDate = DateTime.fromMillisecondsSinceEpoch(
      (data['transactionDateMs'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );
    final createdAt = DateTime.fromMillisecondsSinceEpoch(
      (data['createdAtMs'] as num?)?.toInt() ??
          DateTime.now().millisecondsSinceEpoch,
    );

    await _db.into(_db.stockTransactions).insert(
          StockTransactionsCompanion.insert(
            itemId: item.id,
            userId: user.id,
            type: type.code,
            quantity: qty,
            stockBefore: stockBefore,
            stockAfter: stockAfter,
            transactionDate: txDate,
            unitPrice: Value(unitPrice),
            partyName: Value(partyName),
            outReason: Value(outReason),
            serialNumbersJson:
                Value((data['serialNumbersJson'] ?? '[]').toString()),
            notes: Value(notes),
            createdAt: Value(createdAt),
          ),
        );

    await _markTxApplied(remoteDocId);

    // Kirim notifikasi pop-up instan ke HP ini (baik sebelum login PIN, Admin, maupun Karyawan).
    // Harga beli/modal HANYA ditampilkan jika sedang login sebagai Admin.
    if (notifyIfNew) {
      final activeUser = _getCurrentUser?.call();
      final isViewingAsAdmin = activeUser != null &&
          UserRole.fromCode(activeUser.role) == UserRole.admin;

      if (type == TransactionType.masuk) {
        await NotificationService.instance.showStockInNotification(
          itemName: item.name,
          quantity: qty,
          newStock: stockAfter,
          actorName: userName,
          actorRole: UserRole.fromCode(userRole),
          supplier: partyName,
          unitPurchasePrice: unitPrice,
          showPurchasePrice: isViewingAsAdmin,
        );
      } else if (type == TransactionType.keluar) {
        await NotificationService.instance.showStockOutNotification(
          itemName: item.name,
          quantity: qty,
          remainingStock: stockAfter,
          reason: OutReason.fromCode(outReason),
          actorName: userName,
          actorRole: UserRole.fromCode(userRole),
          buyerOrDestination: partyName,
          salePricePerUnit: unitPrice,
        );
      }
    }

    return true;
  }

  Future<void> _refreshWarrantyReminders() async {
    final items = await _db.select(_db.items).get();
    await NotificationService.instance.syncWarrantyReminders(
      items,
      showImmediateSummary: true,
    );
  }

  Future<void> _markTxApplied(String docId) async {
    final prefs = await SharedPreferences.getInstance();
    final set = (prefs.getStringList(_prefAppliedTxIds) ?? []).toSet();
    set.add(docId);
    // Simpan maksimal 1000 ID terbaru agar SharedPreferences tetap ringan.
    final list = set.length > 1000 ? set.skip(set.length - 1000).toList() : set.toList();
    await prefs.setStringList(_prefAppliedTxIds, list);
  }

  void _touchSynced() {
    _setStatus(
      CloudSyncStatus(
        available: true,
        syncing: false,
        lastSyncedAt: DateTime.now(),
        message: 'Tersinkron dengan cloud',
      ),
    );
  }

  void _setStatus(CloudSyncStatus status) {
    _ref.read(cloudSyncStatusProvider.notifier).update(status);
  }

  String _docKey(String raw) {
    final cleaned =
        raw.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9_-]'), '_');
    return cleaned.isEmpty ? 'unknown' : cleaned;
  }

  String _userDocKey(String name, String role) {
    return '${_docKey(role)}__${_docKey(name)}';
  }

  String _txDocKey(String barcode, StockTransaction tx) {
    return '${_docKey(barcode)}_${tx.type}_${tx.quantity}_${tx.stockBefore}_${tx.stockAfter}_${tx.createdAt.millisecondsSinceEpoch}';
  }

  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
    _started = false;
  }
}
