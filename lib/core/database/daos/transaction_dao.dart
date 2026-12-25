import 'dart:convert';

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../../constants/app_constants.dart';

/// Transaksi stok yang sudah digabung dengan info nama barang & pengguna.
class StockTransactionDetail {
  const StockTransactionDetail({
    required this.transaction,
    required this.itemName,
    required this.itemBarcode,
    required this.itemCategory,
    required this.userName,
  });

  final StockTransaction transaction;
  final String itemName;
  final String itemBarcode;
  final String itemCategory;
  final String userName;

  List<String> get serialNumbers {
    try {
      final decoded = jsonDecode(transaction.serialNumbersJson);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}
    return const [];
  }

  TransactionType get typeEnum => TransactionType.fromCode(transaction.type);
  OutReason get outReasonEnum => OutReason.fromCode(transaction.outReason);
}

/// Operasi database atomik untuk barang masuk, keluar, dan koreksi.
/// Tidak ada metode hapus transaksi: semua kesalahan wajib dikoreksi.
class TransactionDao {
  TransactionDao(this._db);
  final AppDatabase _db;

  /// Stream riwayat transaksi satu barang (terbaru di atas).
  Stream<List<StockTransactionDetail>> watchItemHistory(int itemId) {
    final query = _db.select(_db.stockTransactions).join([
      innerJoin(_db.items, _db.items.id.equalsExp(_db.stockTransactions.itemId)),
      innerJoin(_db.users, _db.users.id.equalsExp(_db.stockTransactions.userId)),
    ])
      ..where(_db.stockTransactions.itemId.equals(itemId))
      ..orderBy([
        OrderingTerm.desc(_db.stockTransactions.transactionDate),
        OrderingTerm.desc(_db.stockTransactions.id),
      ]);

    return query.watch().map(_mapJoinedRows);
  }

  /// Mencatat transaksi barang masuk secara atomik.
  Future<int> recordStockIn({
    required int itemId,
    required int userId,
    required int quantity,
    required DateTime transactionDate,
    required String supplier,
    int? purchasePrice,
    required List<String> serialNumbers,
    required String notes,
  }) async {
    if (quantity <= 0) {
      throw StateError('Jumlah barang masuk harus lebih dari 0.');
    }

    return _db.transaction(() async {
      final item = await (_db.select(_db.items)
            ..where((i) => i.id.equals(itemId)))
          .getSingleOrNull();
      if (item == null) {
        throw StateError('Barang tidak ditemukan.');
      }

      final category = ItemCategory.fromCode(item.category);
      final cleanedSerials =
          serialNumbers.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

      if (cleanedSerials.toSet().length != cleanedSerials.length) {
        throw StateError('Terdapat nomor seri ganda pada input.');
      }

      if (category.requiresSerialNumber && cleanedSerials.length != quantity) {
        throw StateError(
          'Kategori ${category.label} membutuhkan tepat $quantity nomor seri.',
        );
      }

      // Pastikan tidak ada nomor seri yang sudah pernah terdaftar pada barang ini.
      for (final sn in cleanedSerials) {
        final existingSn = await (_db.select(_db.serialNumbers)
              ..where((s) =>
                  s.itemId.equals(itemId) & s.serialNumber.equals(sn)))
            .getSingleOrNull();
        if (existingSn != null) {
          throw StateError(
            'Nomor seri "$sn" sudah terdaftar (status: ${SerialStatus.fromCode(existingSn.status).label}).',
          );
        }
      }

      final effectivePrice = purchasePrice ?? item.purchasePrice;
      final stockBefore = item.stock;
      final stockAfter = stockBefore + quantity;
      final now = DateTime.now();

      final txId = await _db.into(_db.stockTransactions).insert(
            StockTransactionsCompanion.insert(
              itemId: itemId,
              userId: userId,
              type: TransactionType.masuk.code,
              quantity: quantity,
              stockBefore: stockBefore,
              stockAfter: stockAfter,
              transactionDate: transactionDate,
              unitPrice: Value(effectivePrice),
              partyName: Value(supplier.trim()),
              serialNumbersJson: Value(jsonEncode(cleanedSerials)),
              notes: Value(notes.trim()),
              createdAt: Value(now),
            ),
          );

      for (final sn in cleanedSerials) {
        await _db.into(_db.serialNumbers).insert(
              SerialNumbersCompanion.insert(
                itemId: itemId,
                serialNumber: sn,
                status: Value(SerialStatus.tersedia.code),
                dateIn: transactionDate,
                inTransactionId: Value(txId),
                notes: Value(notes.trim()),
              ),
            );
      }

      await (_db.update(_db.items)..where((i) => i.id.equals(itemId))).write(
        ItemsCompanion(
          stock: Value(stockAfter),
          purchasePrice: Value(effectivePrice),
          supplier: Value(
            supplier.trim().isNotEmpty ? supplier.trim() : item.supplier,
          ),
          updatedAt: Value(now),
        ),
      );

      return txId;
    });
  }

  /// Mencatat transaksi barang keluar secara atomik.
  /// Mencegah stok minus dan mencegah nomor seri keluar dua kali.
  Future<int> recordStockOut({
    required int itemId,
    required int userId,
    required int quantity,
    required DateTime transactionDate,
    required String buyerOrDestination,
    required int salePrice,
    required OutReason reason,
    required List<String> serialNumbers,
    required String notes,
  }) async {
    if (quantity <= 0) {
      throw StateError('Jumlah barang keluar harus lebih dari 0.');
    }

    return _db.transaction(() async {
      final item = await (_db.select(_db.items)
            ..where((i) => i.id.equals(itemId)))
          .getSingleOrNull();
      if (item == null) {
        throw StateError('Barang tidak ditemukan.');
      }

      if (item.stock < quantity) {
        throw StateError(
          'Stok tidak mencukupi. Stok tersedia: ${item.stock} unit.',
        );
      }

      final category = ItemCategory.fromCode(item.category);
      final cleanedSerials =
          serialNumbers.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

      if (cleanedSerials.toSet().length != cleanedSerials.length) {
        throw StateError('Terdapat nomor seri ganda yang dipilih.');
      }

      if (category.requiresSerialNumber && cleanedSerials.length != quantity) {
        throw StateError(
          'Pilih tepat $quantity nomor seri tersedia untuk ${category.label}.',
        );
      }

      final snRows = <SerialNumber>[];
      for (final sn in cleanedSerials) {
        final row = await (_db.select(_db.serialNumbers)
              ..where((s) =>
                  s.itemId.equals(itemId) & s.serialNumber.equals(sn)))
            .getSingleOrNull();
        if (row == null) {
          throw StateError('Nomor seri "$sn" tidak ditemukan untuk barang ini.');
        }
        if (row.status != SerialStatus.tersedia.code) {
          throw StateError(
            'Nomor seri "$sn" sudah keluar (${SerialStatus.fromCode(row.status).label}) dan tidak bisa dikeluarkan lagi.',
          );
        }
        snRows.add(row);
      }

      final stockBefore = item.stock;
      final stockAfter = stockBefore - quantity;
      if (stockAfter < 0) {
        throw StateError('Stok tidak boleh menjadi minus.');
      }

      final now = DateTime.now();
      final txId = await _db.into(_db.stockTransactions).insert(
            StockTransactionsCompanion.insert(
              itemId: itemId,
              userId: userId,
              type: TransactionType.keluar.code,
              quantity: quantity,
              stockBefore: stockBefore,
              stockAfter: stockAfter,
              transactionDate: transactionDate,
              unitPrice: Value(salePrice),
              partyName: Value(buyerOrDestination.trim()),
              outReason: Value(reason.code),
              serialNumbersJson: Value(jsonEncode(cleanedSerials)),
              notes: Value(notes.trim()),
              createdAt: Value(now),
            ),
          );

      final nextStatus = SerialStatus.fromOutReason(reason);
      for (final row in snRows) {
        await (_db.update(_db.serialNumbers)
              ..where((s) => s.id.equals(row.id)))
            .write(
          SerialNumbersCompanion(
            status: Value(nextStatus.code),
            dateOut: Value(transactionDate),
            outTransactionId: Value(txId),
          ),
        );
      }

      await (_db.update(_db.items)..where((i) => i.id.equals(itemId))).write(
        ItemsCompanion(
          stock: Value(stockAfter),
          updatedAt: Value(now),
        ),
      );

      return txId;
    });
  }

  /// Mencatat transaksi koreksi (menambah atau mengurangi stok tanpa menghapus riwayat).
  Future<int> recordCorrection({
    required int itemId,
    required int userId,
    required bool isIncoming,
    required int quantity,
    required DateTime transactionDate,
    int? referenceTransactionId,
    required List<String> serialNumbers,
    required String reasonNote,
  }) async {
    if (quantity <= 0) {
      throw StateError('Jumlah koreksi harus lebih dari 0.');
    }
    if (reasonNote.trim().isEmpty) {
      throw StateError('Alasan/catatan koreksi wajib diisi.');
    }

    return _db.transaction(() async {
      final item = await (_db.select(_db.items)
            ..where((i) => i.id.equals(itemId)))
          .getSingleOrNull();
      if (item == null) {
        throw StateError('Barang tidak ditemukan.');
      }

      final stockBefore = item.stock;
      final stockAfter =
          isIncoming ? stockBefore + quantity : stockBefore - quantity;
      if (stockAfter < 0) {
        throw StateError(
          'Koreksi keluar ditolak: stok tidak boleh minus (stok saat ini: $stockBefore).',
        );
      }

      final cleanedSerials =
          serialNumbers.map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
      final category = ItemCategory.fromCode(item.category);
      if (category.requiresSerialNumber &&
          cleanedSerials.isNotEmpty &&
          cleanedSerials.length != quantity) {
        throw StateError(
          'Jumlah nomor seri koreksi harus sama dengan jumlah koreksi ($quantity).',
        );
      }

      if (!isIncoming) {
        for (final sn in cleanedSerials) {
          final row = await (_db.select(_db.serialNumbers)
                ..where((s) =>
                    s.itemId.equals(itemId) & s.serialNumber.equals(sn)))
              .getSingleOrNull();
          if (row == null || row.status != SerialStatus.tersedia.code) {
            throw StateError(
              'Nomor seri "$sn" tidak berstatus Tersedia untuk dikoreksi keluar.',
            );
          }
        }
      }

      final now = DateTime.now();
      final type = isIncoming
          ? TransactionType.koreksiMasuk
          : TransactionType.koreksiKeluar;

      final txId = await _db.into(_db.stockTransactions).insert(
            StockTransactionsCompanion.insert(
              itemId: itemId,
              userId: userId,
              type: type.code,
              quantity: quantity,
              stockBefore: stockBefore,
              stockAfter: stockAfter,
              transactionDate: transactionDate,
              unitPrice: Value(isIncoming ? item.purchasePrice : item.salePrice),
              partyName: const Value('Koreksi Stok'),
              serialNumbersJson: Value(jsonEncode(cleanedSerials)),
              referenceTransactionId: Value(referenceTransactionId),
              notes: Value(reasonNote.trim()),
              createdAt: Value(now),
            ),
          );

      if (isIncoming) {
        for (final sn in cleanedSerials) {
          final existing = await (_db.select(_db.serialNumbers)
                ..where((s) =>
                    s.itemId.equals(itemId) & s.serialNumber.equals(sn)))
              .getSingleOrNull();
          if (existing == null) {
            await _db.into(_db.serialNumbers).insert(
                  SerialNumbersCompanion.insert(
                    itemId: itemId,
                    serialNumber: sn,
                    status: Value(SerialStatus.tersedia.code),
                    dateIn: transactionDate,
                    inTransactionId: Value(txId),
                    notes: Value('Koreksi masuk: ${reasonNote.trim()}'),
                  ),
                );
          } else if (existing.status != SerialStatus.tersedia.code) {
            await (_db.update(_db.serialNumbers)
                  ..where((s) => s.id.equals(existing.id)))
                .write(
              SerialNumbersCompanion(
                status: Value(SerialStatus.tersedia.code),
                dateOut: const Value(null),
                notes: Value('Dipulihkan koreksi #$txId: ${reasonNote.trim()}'),
              ),
            );
          } else {
            throw StateError('Nomor seri "$sn" sudah berstatus Tersedia.');
          }
        }
      } else {
        for (final sn in cleanedSerials) {
          await (_db.update(_db.serialNumbers)
                ..where((s) =>
                    s.itemId.equals(itemId) & s.serialNumber.equals(sn)))
              .write(
            SerialNumbersCompanion(
              status: Value(SerialStatus.koreksiKeluar.code),
              dateOut: Value(transactionDate),
              outTransactionId: Value(txId),
              notes: Value('Koreksi keluar: ${reasonNote.trim()}'),
            ),
          );
        }
      }

      await (_db.update(_db.items)..where((i) => i.id.equals(itemId))).write(
        ItemsCompanion(
          stock: Value(stockAfter),
          updatedAt: Value(now),
        ),
      );

      return txId;
    });
  }

  List<StockTransactionDetail> _mapJoinedRows(List<TypedResult> rows) {
    return rows.map((row) {
      final tx = row.readTable(_db.stockTransactions);
      final item = row.readTable(_db.items);
      final user = row.readTable(_db.users);
      return StockTransactionDetail(
        transaction: tx,
        itemName: item.name,
        itemBarcode: item.barcode,
        itemCategory: item.category,
        userName: user.name,
      );
    }).toList();
  }
}
