import 'dart:async';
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

typedef SyncRefreshCallback = void Function();

final cloudSyncServiceProvider = Provider<CloudSyncService>((ref) {
  final service = CloudSyncService(ref);
  ref.onDispose(service.dispose);
  return service;
});

/// Layanan sinkronisasi dua arah **Firebase Firestore <-> Drift SQLite**
/// (tetap memakai database Firebase `aplikasi-artha-techno` & koleksi `users` lama!).
///
/// Koleksi aktif:
/// - `users` (dipertahankan dari versi sebelumnya)
/// - `service_orders` (seluruh proses servis & jadwal alarm sinkron ke 2 HP)
/// - `service_logs` (riwayat perubahan status)
/// - `deleted_service_orders` (tombstone hapus oleh Admin)
class CloudSyncService {
  CloudSyncService(this._ref);
  final Ref _ref;

  static const String _prefDeviceId = 'cloud_sync_device_id';
  static const String _prefLegacyCleanupDone = 'legacy_stock_cleanup_done_v1';
  static const String _prefLastNotifiedLogMs =
      'cloud_sync_last_notified_service_log_ms_v1';

  // Koleksi aktif
  static const String _colUsers = 'users';
  static const String _colOrders = 'service_orders';
  static const String _colLogs = 'service_logs';
  static const String _colDeletedOrders = 'deleted_service_orders';

  // Koleksi lama (stok barang & foto) yang hanya dibersihkan jika Admin menekan tombol bersih.
  static const List<String> _legacyCollections = [
    'items',
    'item_photos',
    'deleted_items',
    'serial_numbers',
    'stock_transactions',
  ];

  bool _firebaseReady = false;
  bool _started = false;
  String _deviceId = '';
  int _lastNotifiedLogMs = 0;
  SyncRefreshCallback? _onDataChanged;

  final List<StreamSubscription<QuerySnapshot<Map<String, dynamic>>>> _subs =
      [];
  final Set<String> _deletedUuidsCache = {};

  FirebaseFirestore get _firestore => FirebaseFirestore.instance;
  AppDatabase get _db => _ref.read(appDatabaseProvider);

  bool get isReady => _firebaseReady;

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

  /// Memulai listener real-time agar servisan yang diinput langsung muncul di ke-2 HP.
  Future<void> start({
    required SyncRefreshCallback onDataChanged,
  }) async {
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

    final savedLast = prefs.getInt(_prefLastNotifiedLogMs);
    if (savedLast == null) {
      _lastNotifiedLogMs = DateTime.now().millisecondsSinceEpoch;
      await prefs.setInt(_prefLastNotifiedLogMs, _lastNotifiedLogMs);
    } else {
      _lastNotifiedLogMs = savedLast;
    }

    _attachListeners();
    unawaited(syncNow());
    unawaited(_runLegacyStockCleanupOnce());
  }

  /// Membersihkan koleksi stok & foto lama di Firebase secara otomatis satu kali
  /// tanpa menghapus database Firebase, koleksi `users`, maupun data servis baru.
  Future<void> _runLegacyStockCleanupOnce() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_prefLegacyCleanupDone) ?? false) return;
      await cleanupLegacyStockCollections();
      await prefs.setBool(_prefLegacyCleanupDone, true);
    } catch (e) {
      debugPrint('Auto legacy stock cleanup skipped: $e');
    }
  }

  void _attachListeners() {
    // 1. Pengguna (Admin & Karyawan)
    _subs.add(
      _firestore.collection(_colUsers).snapshots().listen(
        (snap) async {
          for (final change in snap.docChanges) {
            if (change.type == DocumentChangeType.removed) continue;
            final data = change.doc.data();
            if (data == null) continue;
            await _applyRemoteUser(data);
          }
          _onDataChanged?.call();
        },
        onError: (e) => debugPrint('User listener error: $e'),
      ),
    );

    // 2. Tombstone hapus servis oleh Admin
    _subs.add(
      _firestore.collection(_colDeletedOrders).snapshots().listen(
        (snap) async {
          var changed = false;
          for (final change in snap.docChanges) {
            final uuid = change.doc.id;
            if (change.type == DocumentChangeType.removed) {
              _deletedUuidsCache.remove(uuid);
              continue;
            }
            _deletedUuidsCache.add(uuid);
            await _ref.read(serviceDaoProvider).deleteOrderByUuid(uuid);
            changed = true;
          }
          if (changed) {
            await _resyncAlarms();
            _onDataChanged?.call();
          }
        },
        onError: (e) => debugPrint('Deleted orders listener error: $e'),
      ),
    );

    // 3. Data servis & alarm real-time
    _subs.add(
      _firestore.collection(_colOrders).snapshots().listen(
        (snap) async {
          var changed = false;
          for (final change in snap.docChanges) {
            final data = change.doc.data();
            if (change.type == DocumentChangeType.removed) {
              await _ref
                  .read(serviceDaoProvider)
                  .deleteOrderByUuid(change.doc.id);
              changed = true;
              continue;
            }
            if (data == null) continue;
            final uuid = (data['syncUuid'] ?? change.doc.id).toString();
            if (_deletedUuidsCache.contains(uuid)) continue;
            final updated = await _applyRemoteOrder(uuid, data);
            if (updated) changed = true;
          }
          if (changed) {
            await _resyncAlarms();
            _onDataChanged?.call();
            _setStatus(
              CloudSyncStatus(
                available: true,
                syncing: false,
                lastSyncedAt: DateTime.now(),
                message: 'Tersinkron real-time dengan cloud',
              ),
            );
          }
        },
        onError: (e) => debugPrint('Orders listener error: $e'),
      ),
    );

    // 4. Riwayat status (memicu notifikasi pop-up instan di HP lain!)
    _subs.add(
      _firestore.collection(_colLogs).snapshots().listen(
        (snap) async {
          var maxSeenMs = _lastNotifiedLogMs;
          for (final change in snap.docChanges) {
            if (change.type != DocumentChangeType.added) continue;
            final data = change.doc.data();
            if (data == null) continue;
            final uuid = (data['syncUuid'] ?? change.doc.id).toString();
            await _applyRemoteLog(uuid, data);

            final createdMs = _asInt(data['createdAtMs']);
            final originDevice = (data['deviceId'] ?? '').toString();
            final orderUuid = (data['serviceOrderUuid'] ?? '').toString();

            if (createdMs > maxSeenMs) maxSeenMs = createdMs;

            // Tampilkan pop-up instan bila perubahan berasal dari HP lain dan masih baru!
            final isFromOtherDevice =
                originDevice.isNotEmpty && originDevice != _deviceId;
            if (isFromOtherDevice &&
                createdMs > _lastNotifiedLogMs &&
                !_deletedUuidsCache.contains(orderUuid)) {
              await _notifyRemoteLogEvent(data);
            }
          }
          if (maxSeenMs > _lastNotifiedLogMs) {
            _lastNotifiedLogMs = maxSeenMs;
            final prefs = await SharedPreferences.getInstance();
            await prefs.setInt(_prefLastNotifiedLogMs, _lastNotifiedLogMs);
          }
          _onDataChanged?.call();
        },
        onError: (e) => debugPrint('Logs listener error: $e'),
      ),
    );
  }

  /// Tarik tombstone hapus & seluruh data terbaru, lalu unggah data lokal yang belum masuk cloud.
  Future<void> syncNow() async {
    if (!_firebaseReady) {
      await initializeFirebase();
      if (!_firebaseReady) return;
    }

    _setStatus(
      const CloudSyncStatus(
        available: true,
        syncing: true,
        message: 'Menyinkronkan data servis...',
      ),
    );

    try {
      final dao = _ref.read(serviceDaoProvider);

      // 1. Cek tombstone hapus terlebih dahulu agar data terhapus tidak muncul lagi.
      final deletedSnap = await _firestore.collection(_colDeletedOrders).get();
      for (final doc in deletedSnap.docs) {
        _deletedUuidsCache.add(doc.id);
        await dao.deleteOrderByUuid(doc.id);
      }

      // 2. Tarik seluruh pengguna cloud -> lokal.
      final usersSnap = await _firestore.collection(_colUsers).get();
      for (final doc in usersSnap.docs) {
        await _applyRemoteUser(doc.data());
      }

      // 3. Tarik seluruh service_orders cloud -> lokal.
      final ordersSnap = await _firestore.collection(_colOrders).get();
      for (final doc in ordersSnap.docs) {
        if (_deletedUuidsCache.contains(doc.id)) continue;
        await _applyRemoteOrder(doc.id, doc.data());
      }

      // 4. Tarik seluruh service_logs cloud -> lokal.
      final logsSnap = await _firestore.collection(_colLogs).get();
      for (final doc in logsSnap.docs) {
        await _applyRemoteLog(doc.id, doc.data());
      }

      // 5. Dorong seluruh pengguna lokal & service_orders yang belum dihapus -> cloud.
      final localUsers = await _db.select(_db.users).get();
      for (final u in localUsers) {
        await pushUser(u);
      }

      final localOrders = await dao.getAllOrders();
      for (final o in localOrders) {
        if (_deletedUuidsCache.contains(o.syncUuid)) {
          await dao.deleteOrderByUuid(o.syncUuid);
          continue;
        }
        await pushOrder(o);
      }

      final localLogs = await dao.getAllLogs();
      for (final l in localLogs) {
        if (_deletedUuidsCache.contains(l.serviceOrderUuid)) continue;
        await pushLog(l);
      }

      await _resyncAlarms();
      _onDataChanged?.call();

      _setStatus(
        CloudSyncStatus(
          available: true,
          syncing: false,
          lastSyncedAt: DateTime.now(),
          message: 'Tersinkron real-time dengan cloud',
        ),
      );
    } catch (e) {
      debugPrint('syncNow error: $e');
      _setStatus(
        const CloudSyncStatus(
          available: true,
          syncing: false,
          message: 'Gagal sinkron sementara (mode offline aktif)',
        ),
      );
    }
  }

  /// Unggah satu pengguna (Admin/Karyawan) ke koleksi `users`.
  Future<void> pushUser(User user) async {
    if (!_firebaseReady) return;
    try {
      await _firestore.collection(_colUsers).doc(user.pinHash).set(
        {
          'name': user.name,
          'role': user.role,
          'pinHash': user.pinHash,
          'isActive': user.isActive,
          'updatedAtMs': DateTime.now().millisecondsSinceEpoch,
          'deviceId': _deviceId,
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('pushUser error: $e');
    }
  }

  /// Unggah satu data servis ke koleksi `service_orders`.
  Future<void> pushOrder(ServiceOrder order) async {
    if (!_firebaseReady) return;
    try {
      await _firestore.collection(_colOrders).doc(order.syncUuid).set(
        {
          'syncUuid': order.syncUuid,
          'serviceCode': order.serviceCode,
          'customerName': order.customerName,
          'customerPhone': order.customerPhone,
          'deviceType': order.deviceType,
          'brandModel': order.brandModel,
          'serialNumber': order.serialNumber,
          'accessories': order.accessories,
          'physicalCondition': order.physicalCondition,
          'complaint': order.complaint,
          'diagnosis': order.diagnosis,
          'repairAction': order.repairAction,
          'status': order.status,
          'cancelReason': order.cancelReason,
          'cancelNote': order.cancelNote,
          'estimatedCost': order.estimatedCost,
          'finalCost': order.finalCost,
          'internalCost': order.internalCost,
          'paymentMethod': order.paymentMethod,
          'technicianName': order.technicianName,
          'receivedByName': order.receivedByName,
          'pickedUpBy': order.pickedUpBy,
          'notes': order.notes,
          'receivedAtMs': order.receivedAt.millisecondsSinceEpoch,
          'checkStartedAtMs': order.checkStartedAt?.millisecondsSinceEpoch,
          'checkAlarmAtMs': order.checkAlarmAt?.millisecondsSinceEpoch,
          'checkFollowupAtMs': order.checkFollowupAt?.millisecondsSinceEpoch,
          'workStartedAtMs': order.workStartedAt?.millisecondsSinceEpoch,
          'workDeadlineAtMs': order.workDeadlineAt?.millisecondsSinceEpoch,
          'completedAtMs': order.completedAt?.millisecondsSinceEpoch,
          'pickupDeadlineAtMs': order.pickupDeadlineAt?.millisecondsSinceEpoch,
          'pickedUpAtMs': order.pickedUpAt?.millisecondsSinceEpoch,
          'cancelledAtMs': order.cancelledAt?.millisecondsSinceEpoch,
          'createdAtMs': order.createdAt.millisecondsSinceEpoch,
          'updatedAtMs': order.updatedAt.millisecondsSinceEpoch,
          'deviceId': _deviceId,
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('pushOrder error: $e');
    }
  }

  /// Unggah satu log perubahan status ke `service_logs`.
  Future<void> pushLog(ServiceLog log) async {
    if (!_firebaseReady) return;
    try {
      await _firestore.collection(_colLogs).doc(log.syncUuid).set(
        {
          'syncUuid': log.syncUuid,
          'serviceOrderUuid': log.serviceOrderUuid,
          'serviceCode': log.serviceCode,
          'fromStatus': log.fromStatus,
          'toStatus': log.toStatus,
          'actorName': log.actorName,
          'actorRole': log.actorRole,
          'note': log.note,
          'createdAtMs': log.createdAt.millisecondsSinceEpoch,
          'deviceId': _deviceId,
        },
        SetOptions(merge: true),
      );
    } catch (e) {
      debugPrint('pushLog error: $e');
    }
  }

  /// Hapus data servis di Firestore + tulis tombstone agar ikut terhapus di HP ke-2.
  Future<void> deleteOrderRemote(String syncUuid) async {
    if (!_firebaseReady) return;
    _deletedUuidsCache.add(syncUuid);
    try {
      await _firestore.collection(_colDeletedOrders).doc(syncUuid).set({
        'syncUuid': syncUuid,
        'deletedAtMs': DateTime.now().millisecondsSinceEpoch,
        'deviceId': _deviceId,
      });
      await _firestore.collection(_colOrders).doc(syncUuid).delete();

      final logQuery = await _firestore
          .collection(_colLogs)
          .where('serviceOrderUuid', isEqualTo: syncUuid)
          .get();
      for (final doc in logQuery.docs) {
        await doc.reference.delete();
      }
    } catch (e) {
      debugPrint('deleteOrderRemote error: $e');
    }
  }

  /// Khusus Admin: menghapus koleksi lama barang & foto di Firebase Firestore
  /// TANPA menghapus database Firebase, koleksi `users`, maupun data servis baru.
  Future<int> cleanupLegacyStockCollections() async {
    if (!_firebaseReady) {
      await initializeFirebase();
      if (!_firebaseReady) {
        throw StateError('Firebase belum terhubung. Pastikan internet aktif.');
      }
    }

    var deletedCount = 0;
    for (final col in _legacyCollections) {
      while (true) {
        final snap = await _firestore.collection(col).limit(200).get();
        if (snap.docs.isEmpty) break;
        final batch = _firestore.batch();
        for (final doc in snap.docs) {
          batch.delete(doc.reference);
          deletedCount++;
        }
        await batch.commit();
      }
    }
    return deletedCount;
  }

  Future<void> _applyRemoteUser(Map<String, dynamic> data) async {
    final pinHash = (data['pinHash'] ?? '').toString().trim();
    final name = (data['name'] ?? '').toString().trim();
    final role = (data['role'] ?? UserRole.karyawan.code).toString().trim();
    final isActive = data['isActive'] is bool ? data['isActive'] as bool : true;
    if (pinHash.isEmpty || name.isEmpty) return;

    final existing = await (_db.select(_db.users)
          ..where((u) => u.pinHash.equals(pinHash)))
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
          name: Value(name),
          role: Value(role),
          isActive: Value(isActive),
        ),
      );
    }
  }

  Future<bool> _applyRemoteOrder(String uuid, Map<String, dynamic> data) async {
    final serviceCode = (data['serviceCode'] ?? '').toString().trim();
    final customerName = (data['customerName'] ?? '').toString().trim();
    final brandModel = (data['brandModel'] ?? '').toString().trim();
    final complaint = (data['complaint'] ?? '').toString().trim();
    if (serviceCode.isEmpty || customerName.isEmpty || brandModel.isEmpty) {
      return false;
    }

    final receivedAt = _asDateTime(data['receivedAtMs']) ?? DateTime.now();
    final createdAt = _asDateTime(data['createdAtMs']) ?? receivedAt;
    final updatedAt = _asDateTime(data['updatedAtMs']) ?? createdAt;

    return _ref.read(serviceDaoProvider).upsertFromRemote(
          ServiceOrdersCompanion.insert(
            syncUuid: uuid,
            serviceCode: serviceCode,
            customerName: customerName,
            customerPhone: Value((data['customerPhone'] ?? '').toString()),
            deviceType:
                (data['deviceType'] ?? ServiceDeviceType.laptop.code).toString(),
            brandModel: brandModel,
            serialNumber: Value((data['serialNumber'] ?? '').toString()),
            accessories: Value((data['accessories'] ?? '').toString()),
            physicalCondition:
                Value((data['physicalCondition'] ?? '').toString()),
            complaint: complaint.isEmpty ? '-' : complaint,
            diagnosis: Value((data['diagnosis'] ?? '').toString()),
            repairAction: Value((data['repairAction'] ?? '').toString()),
            status:
                Value((data['status'] ?? ServiceStatus.diterima.code).toString()),
            cancelReason: Value((data['cancelReason'] ?? '').toString()),
            cancelNote: Value((data['cancelNote'] ?? '').toString()),
            estimatedCost: Value(_asInt(data['estimatedCost'])),
            finalCost: Value(_asInt(data['finalCost'])),
            internalCost: Value(_asInt(data['internalCost'])),
            paymentMethod: Value((data['paymentMethod'] ?? '').toString()),
            technicianName: Value((data['technicianName'] ?? '').toString()),
            receivedByName: Value((data['receivedByName'] ?? '').toString()),
            pickedUpBy: Value((data['pickedUpBy'] ?? '').toString()),
            notes: Value((data['notes'] ?? '').toString()),
            receivedAt: receivedAt,
            checkStartedAt: Value(_asDateTime(data['checkStartedAtMs'])),
            checkAlarmAt: Value(_asDateTime(data['checkAlarmAtMs'])),
            checkFollowupAt: Value(_asDateTime(data['checkFollowupAtMs'])),
            workStartedAt: Value(_asDateTime(data['workStartedAtMs'])),
            workDeadlineAt: Value(_asDateTime(data['workDeadlineAtMs'])),
            completedAt: Value(_asDateTime(data['completedAtMs'])),
            pickupDeadlineAt: Value(_asDateTime(data['pickupDeadlineAtMs'])),
            pickedUpAt: Value(_asDateTime(data['pickedUpAtMs'])),
            cancelledAt: Value(_asDateTime(data['cancelledAtMs'])),
            createdAt: Value(createdAt),
            updatedAt: Value(updatedAt),
          ),
        );
  }

  Future<void> _applyRemoteLog(String uuid, Map<String, dynamic> data) async {
    final orderUuid = (data['serviceOrderUuid'] ?? '').toString().trim();
    final toStatus = (data['toStatus'] ?? '').toString().trim();
    if (orderUuid.isEmpty || toStatus.isEmpty) return;

    final createdAt = _asDateTime(data['createdAtMs']) ?? DateTime.now();
    await _ref.read(serviceDaoProvider).insertLogFromRemote(
          ServiceLogsCompanion.insert(
            syncUuid: uuid,
            serviceOrderUuid: orderUuid,
            serviceCode: Value((data['serviceCode'] ?? '').toString()),
            fromStatus: Value((data['fromStatus'] ?? '').toString()),
            toStatus: toStatus,
            actorName: Value((data['actorName'] ?? '').toString()),
            actorRole: Value((data['actorRole'] ?? '').toString()),
            note: Value((data['note'] ?? '').toString()),
            createdAt: Value(createdAt),
          ),
        );
  }

  Future<void> _notifyRemoteLogEvent(Map<String, dynamic> data) async {
    final orderUuid = (data['serviceOrderUuid'] ?? '').toString();
    final fromStatus = (data['fromStatus'] ?? '').toString();
    final toStatusCode = (data['toStatus'] ?? '').toString();
    final actorName = (data['actorName'] ?? '').toString();
    final actorRole = (data['actorRole'] ?? '').toString();
    final note = (data['note'] ?? '').toString();

    final order =
        await _ref.read(serviceDaoProvider).getOrderByUuid(orderUuid);
    if (order == null) return;

    final toStatus = ServiceStatus.fromCode(toStatusCode);
    final isNew = fromStatus.isEmpty;
    final title = isNew
        ? 'Servis Baru Diterima!'
        : (fromStatus == toStatusCode
            ? 'Update Servis: ${order.serviceCode}'
            : 'Status Servis: ${toStatus.label}');

    await NotificationService.instance.showServiceEventNotification(
      order: order,
      eventTitle: title,
      actorLabel:
          actorRole.isNotEmpty ? '$actorName ($actorRole)' : actorName,
      extraNote: note,
    );
  }

  Future<void> _resyncAlarms() async {
    final orders = await _ref.read(serviceDaoProvider).getActiveOrders();
    await NotificationService.instance.syncServiceAlarms(orders);
  }

  int _asInt(dynamic raw) {
    if (raw is int) return raw;
    if (raw is double) return raw.toInt();
    if (raw is String) return int.tryParse(raw) ?? 0;
    return 0;
  }

  DateTime? _asDateTime(dynamic raw) {
    final ms = _asInt(raw);
    if (ms <= 0) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  void _setStatus(CloudSyncStatus next) {
    _ref.read(cloudSyncStatusProvider.notifier).update(next);
  }

  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _subs.clear();
  }
}
