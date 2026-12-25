import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../../constants/app_constants.dart';

/// Input lengkap untuk menambah barang baru.
class NewItemInput {
  const NewItemInput({
    required this.barcode,
    required this.name,
    required this.category,
    required this.brand,
    required this.modelType,
    required this.specProcessor,
    required this.specRam,
    required this.specStorage,
    required this.specOther,
    required this.condition,
    required this.entryDate,
    this.expiryDate,
    required this.purchasePrice,
    required this.salePrice,
    required this.initialStock,
    required this.minStock,
    required this.supplier,
    required this.rackLocation,
    this.photoPath,
    required this.notes,
    this.initialSerialNumbers = const [],
    required this.createdByUserId,
  });

  final String barcode;
  final String name;
  final ItemCategory category;
  final String brand;
  final String modelType;
  final String specProcessor;
  final String specRam;
  final String specStorage;
  final String specOther;
  final ItemCondition condition;
  final DateTime entryDate;
  final DateTime? expiryDate;
  final int purchasePrice;
  final int salePrice;
  final int initialStock;
  final int minStock;
  final String supplier;
  final String rackLocation;
  final String? photoPath;
  final String notes;
  final List<String> initialSerialNumbers;
  final int createdByUserId;
}

/// Input untuk mengubah master data barang (stok diubah lewat transaksi).
class UpdateItemInput {
  const UpdateItemInput({
    required this.id,
    required this.barcode,
    required this.name,
    required this.category,
    required this.brand,
    required this.modelType,
    required this.specProcessor,
    required this.specRam,
    required this.specStorage,
    required this.specOther,
    required this.condition,
    required this.entryDate,
    this.expiryDate,
    this.purchasePrice,
    required this.salePrice,
    required this.minStock,
    required this.supplier,
    required this.rackLocation,
    this.photoPath,
    required this.clearPhoto,
    required this.notes,
  });

  final int id;
  final String barcode;
  final String name;
  final ItemCategory category;
  final String brand;
  final String modelType;
  final String specProcessor;
  final String specRam;
  final String specStorage;
  final String specOther;
  final ItemCondition condition;
  final DateTime entryDate;
  final DateTime? expiryDate;
  /// Null jika diedit oleh Karyawan agar harga beli lama tetap terjaga.
  final int? purchasePrice;
  final int salePrice;
  final int minStock;
  final String supplier;
  final String rackLocation;
  final String? photoPath;
  final bool clearPhoto;
  final String notes;
}

/// Operasi database untuk data barang dan nomor seri.
class ItemDao {
  ItemDao(this._db);
  final AppDatabase _db;

  Stream<List<Item>> watchAllItems() {
    return (_db.select(_db.items)
          ..orderBy([(i) => OrderingTerm.desc(i.updatedAt)]))
        .watch();
  }

  Future<List<Item>> getAllItems() {
    return (_db.select(_db.items)
          ..orderBy([(i) => OrderingTerm.asc(i.name)]))
        .get();
  }

  Stream<Item?> watchItemById(int id) {
    return (_db.select(_db.items)..where((i) => i.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<Item?> getItemById(int id) {
    return (_db.select(_db.items)..where((i) => i.id.equals(id)))
        .getSingleOrNull();
  }

  Future<Item?> getItemByBarcode(String barcode) {
    final cleaned = barcode.trim();
    return (_db.select(_db.items)..where((i) => i.barcode.equals(cleaned)))
        .getSingleOrNull();
  }

  /// Cari item berdasarkan nomor seri tertentu.
  Future<Item?> findItemBySerialNumber(String serialNumber) async {
    final cleaned = serialNumber.trim();
    final sn = await (_db.select(_db.serialNumbers)
          ..where((s) => s.serialNumber.equals(cleaned)))
        .getSingleOrNull();
    if (sn == null) return null;
    return getItemById(sn.itemId);
  }

  Stream<List<SerialNumber>> watchSerialNumbersForItem(int itemId) {
    return (_db.select(_db.serialNumbers)
          ..where((s) => s.itemId.equals(itemId))
          ..orderBy([
            (s) => OrderingTerm.desc(
                  s.status.equals(SerialStatus.tersedia.code),
                ),
            (s) => OrderingTerm.desc(s.dateIn),
          ]))
        .watch();
  }

  Future<List<SerialNumber>> getAvailableSerialNumbers(int itemId) {
    return (_db.select(_db.serialNumbers)
          ..where((s) =>
              s.itemId.equals(itemId) &
              s.status.equals(SerialStatus.tersedia.code))
          ..orderBy([(s) => OrderingTerm.asc(s.serialNumber)]))
        .get();
  }

  Future<List<SerialNumber>> getAllSerialNumbersForItem(int itemId) {
    return (_db.select(_db.serialNumbers)
          ..where((s) => s.itemId.equals(itemId))
          ..orderBy([(s) => OrderingTerm.asc(s.serialNumber)]))
        .get();
  }

  /// Peta itemId -> daftar serialNumber string (untuk pencarian daftar barang).
  Stream<Map<int, List<String>>> watchAllSerialNumbersMap() {
    return _db.select(_db.serialNumbers).watch().map((rows) {
      final map = <int, List<String>>{};
      for (final row in rows) {
        map.putIfAbsent(row.itemId, () => []).add(row.serialNumber);
      }
      return map;
    });
  }

  /// Menambah barang baru secara atomik. Jika stok awal > 0, otomatis mencatat
  /// transaksi "Barang Masuk" awal dan menyimpan nomor seri per unit.
  Future<Item> createItem(NewItemInput input) async {
    return _db.transaction(() async {
      final barcode = input.barcode.trim();
      final existing = await getItemByBarcode(barcode);
      if (existing != null) {
        throw StateError(
          'Barcode/SKU "$barcode" sudah terdaftar untuk barang "${existing.name}".',
        );
      }

      final normalizedSerials = input.initialSerialNumbers
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      if (normalizedSerials.toSet().length != normalizedSerials.length) {
        throw StateError('Terdapat nomor seri duplikat pada input.');
      }

      if (input.initialStock > 0 &&
          input.category.requiresSerialNumber &&
          normalizedSerials.length != input.initialStock) {
        throw StateError(
          'Kategori ${input.category.label} wajib memiliki ${input.initialStock} nomor seri unik.',
        );
      }

      if (input.initialStock < 0) {
        throw StateError('Stok awal tidak boleh negatif.');
      }

      final now = DateTime.now();
      final itemId = await _db.into(_db.items).insert(
            ItemsCompanion.insert(
              barcode: barcode,
              name: input.name.trim(),
              category: input.category.code,
              brand: Value(input.brand.trim()),
              modelType: Value(input.modelType.trim()),
              specProcessor: Value(input.specProcessor.trim()),
              specRam: Value(input.specRam.trim()),
              specStorage: Value(input.specStorage.trim()),
              specOther: Value(input.specOther.trim()),
              condition: input.condition.code,
              entryDate: input.entryDate,
              expiryDate: Value(input.expiryDate),
              purchasePrice: Value(input.purchasePrice),
              salePrice: Value(input.salePrice),
              stock: Value(input.initialStock),
              minStock: Value(input.minStock),
              supplier: Value(input.supplier.trim()),
              rackLocation: Value(input.rackLocation.trim()),
              photoPath: Value(input.photoPath),
              notes: Value(input.notes.trim()),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      if (input.initialStock > 0) {
        final txId = await _db.into(_db.stockTransactions).insert(
              StockTransactionsCompanion.insert(
                itemId: itemId,
                userId: input.createdByUserId,
                type: TransactionType.masuk.code,
                quantity: input.initialStock,
                stockBefore: 0,
                stockAfter: input.initialStock,
                transactionDate: input.entryDate,
                unitPrice: Value(input.purchasePrice),
                partyName: Value(input.supplier.trim()),
                serialNumbersJson: Value(jsonEncode(normalizedSerials)),
                notes: Value(
                  input.notes.trim().isEmpty
                      ? 'Stok awal pendaftaran barang'
                      : 'Stok awal: ${input.notes.trim()}',
                ),
                createdAt: Value(now),
              ),
            );

        for (final sn in normalizedSerials) {
          await _db.into(_db.serialNumbers).insert(
                SerialNumbersCompanion.insert(
                  itemId: itemId,
                  serialNumber: sn,
                  status: Value(SerialStatus.tersedia.code),
                  dateIn: input.entryDate,
                  inTransactionId: Value(txId),
                  notes: const Value('Stok awal'),
                ),
              );
        }
      }

      return (await getItemById(itemId))!;
    });
  }

  /// Memperbarui metadata barang tanpa mengubah jumlah stok secara langsung.
  Future<Item> updateItem(UpdateItemInput input) async {
    return _db.transaction(() async {
      final current = await getItemById(input.id);
      if (current == null) {
        throw StateError('Barang tidak ditemukan.');
      }

      final barcode = input.barcode.trim();
      final duplicate = await (_db.select(_db.items)
            ..where(
              (i) => i.barcode.equals(barcode) & i.id.isNotValue(input.id),
            ))
          .getSingleOrNull();
      if (duplicate != null) {
        throw StateError(
          'Barcode/SKU "$barcode" sudah digunakan oleh "${duplicate.name}".',
        );
      }

      final nextPhotoPath =
          input.clearPhoto ? null : (input.photoPath ?? current.photoPath);

      await (_db.update(_db.items)..where((i) => i.id.equals(input.id))).write(
        ItemsCompanion(
          barcode: Value(barcode),
          name: Value(input.name.trim()),
          category: Value(input.category.code),
          brand: Value(input.brand.trim()),
          modelType: Value(input.modelType.trim()),
          specProcessor: Value(input.specProcessor.trim()),
          specRam: Value(input.specRam.trim()),
          specStorage: Value(input.specStorage.trim()),
          specOther: Value(input.specOther.trim()),
          condition: Value(input.condition.code),
          entryDate: Value(input.entryDate),
          expiryDate: Value(input.expiryDate),
          purchasePrice: Value(input.purchasePrice ?? current.purchasePrice),
          salePrice: Value(input.salePrice),
          minStock: Value(input.minStock),
          supplier: Value(input.supplier.trim()),
          rackLocation: Value(input.rackLocation.trim()),
          photoPath: Value(nextPhotoPath),
          notes: Value(input.notes.trim()),
          updatedAt: Value(DateTime.now()),
        ),
      );

      return (await getItemById(input.id))!;
    });
  }

  /// Menghapus barang beserta nomor seri, riwayat transaksi, dan file foto lokalnya.
  /// Mengembalikan barcode barang yang terhapus (atau null jika tidak ditemukan).
  Future<String?> deleteItemById(int id) async {
    String? deletedBarcode;
    String? photoPath;

    await _db.transaction(() async {
      final current = await getItemById(id);
      if (current == null) return;
      deletedBarcode = current.barcode;
      photoPath = current.photoPath;

      await (_db.delete(_db.serialNumbers)
            ..where((s) => s.itemId.equals(id)))
          .go();
      await (_db.delete(_db.stockTransactions)
            ..where((t) => t.itemId.equals(id)))
          .go();
      await (_db.delete(_db.items)..where((i) => i.id.equals(id))).go();
    });

    if (photoPath != null && photoPath!.isNotEmpty) {
      try {
        final file = File(photoPath!);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (_) {}
    }

    return deletedBarcode;
  }

  /// Menghapus barang lokal berdasarkan barcode (dipakai saat sinkronisasi hapus dari HP lain).
  Future<bool> deleteItemByBarcode(String barcode) async {
    final item = await getItemByBarcode(barcode);
    if (item == null) return false;
    final deleted = await deleteItemById(item.id);
    return deleted != null;
  }
}
