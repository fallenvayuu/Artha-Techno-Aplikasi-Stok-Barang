import 'package:drift/drift.dart';

import '../app_database.dart';
import '../../constants/app_constants.dart';
import 'transaction_dao.dart';

/// Ringkasan statistik untuk halaman Dashboard.
class DashboardSummary {
  const DashboardSummary({
    required this.totalItemTypes,
    required this.totalStockUnits,
    required this.todayInUnits,
    required this.todayOutUnits,
    required this.todayInCount,
    required this.todayOutCount,
    required this.lowStockItems,
    required this.expiringSoonItems,
    required this.totalInventoryValue,
  });

  final int totalItemTypes;
  final int totalStockUnits;
  final int todayInUnits;
  final int todayOutUnits;
  final int todayInCount;
  final int todayOutCount;
  final List<Item> lowStockItems;
  final List<Item> expiringSoonItems;
  /// Total nilai modal stok (hanya ditampilkan ke Admin).
  final int totalInventoryValue;
}

/// Ringkasan laporan berdasarkan rentang tanggal.
class ReportSummary {
  const ReportSummary({
    required this.transactions,
    required this.totalInUnits,
    required this.totalOutUnits,
    required this.totalCorrectionInUnits,
    required this.totalCorrectionOutUnits,
    required this.totalPurchaseValue,
    required this.totalSaleValue,
  });

  final List<StockTransactionDetail> transactions;
  final int totalInUnits;
  final int totalOutUnits;
  final int totalCorrectionInUnits;
  final int totalCorrectionOutUnits;
  final int totalPurchaseValue;
  final int totalSaleValue;

  int get estimatedMargin => totalSaleValue - totalPurchaseValue;
}

/// Operasi pembacaan agregasi untuk Dashboard dan Laporan.
class ReportDao {
  ReportDao(this._db);
  final AppDatabase _db;

  Future<DashboardSummary> getDashboardSummary() async {
    final allItems = await _db.select(_db.items).get();
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    final warningCutoff =
        startOfDay.add(const Duration(days: AppConstants.expiryWarningDays));

    int totalUnits = 0;
    int inventoryValue = 0;
    final lowStock = <Item>[];
    final expiring = <Item>[];

    for (final item in allItems) {
      totalUnits += item.stock;
      inventoryValue += item.stock * item.purchasePrice;
      if (item.stock <= item.minStock) {
        lowStock.add(item);
      }
      if (item.expiryDate != null &&
          item.stock > 0 &&
          !item.expiryDate!.isAfter(warningCutoff)) {
        expiring.add(item);
      }
    }

    lowStock.sort((a, b) => a.stock.compareTo(b.stock));
    expiring.sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));

    final todayTx = await (_db.select(_db.stockTransactions)
          ..where((t) =>
              t.transactionDate.isBiggerOrEqualValue(startOfDay) &
              t.transactionDate.isSmallerThanValue(endOfDay)))
        .get();

    int inUnits = 0;
    int outUnits = 0;
    int inCount = 0;
    int outCount = 0;

    for (final tx in todayTx) {
      if (tx.type == TransactionType.masuk.code) {
        inUnits += tx.quantity;
        inCount++;
      } else if (tx.type == TransactionType.keluar.code) {
        outUnits += tx.quantity;
        outCount++;
      }
    }

    return DashboardSummary(
      totalItemTypes: allItems.length,
      totalStockUnits: totalUnits,
      todayInUnits: inUnits,
      todayOutUnits: outUnits,
      todayInCount: inCount,
      todayOutCount: outCount,
      lowStockItems: lowStock,
      expiringSoonItems: expiring,
      totalInventoryValue: inventoryValue,
    );
  }

  Future<ReportSummary> getReport({
    required DateTime startDate,
    required DateTime endDate,
    TransactionType? filterType,
  }) async {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final endExclusive = DateTime(endDate.year, endDate.month, endDate.day)
        .add(const Duration(days: 1));

    final query = _db.select(_db.stockTransactions).join([
      innerJoin(_db.items, _db.items.id.equalsExp(_db.stockTransactions.itemId)),
      innerJoin(_db.users, _db.users.id.equalsExp(_db.stockTransactions.userId)),
    ])
      ..where(_db.stockTransactions.transactionDate.isBiggerOrEqualValue(start) &
          _db.stockTransactions.transactionDate
              .isSmallerThanValue(endExclusive))
      ..orderBy([
        OrderingTerm.desc(_db.stockTransactions.transactionDate),
        OrderingTerm.desc(_db.stockTransactions.id),
      ]);

    if (filterType != null) {
      query.where(_db.stockTransactions.type.equals(filterType.code));
    }

    final rows = await query.get();
    final list = rows.map((row) {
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

    int inUnits = 0;
    int outUnits = 0;
    int corrInUnits = 0;
    int corrOutUnits = 0;
    int purchaseTotal = 0;
    int saleTotal = 0;

    for (final detail in list) {
      final tx = detail.transaction;
      final type = TransactionType.fromCode(tx.type);
      switch (type) {
        case TransactionType.masuk:
          inUnits += tx.quantity;
          purchaseTotal += tx.quantity * tx.unitPrice;
          break;
        case TransactionType.keluar:
          outUnits += tx.quantity;
          if (tx.outReason == OutReason.terjual.code) {
            saleTotal += tx.quantity * tx.unitPrice;
          }
          break;
        case TransactionType.koreksiMasuk:
          corrInUnits += tx.quantity;
          break;
        case TransactionType.koreksiKeluar:
          corrOutUnits += tx.quantity;
          break;
      }
    }

    return ReportSummary(
      transactions: list,
      totalInUnits: inUnits,
      totalOutUnits: outUnits,
      totalCorrectionInUnits: corrInUnits,
      totalCorrectionOutUnits: corrOutUnits,
      totalPurchaseValue: purchaseTotal,
      totalSaleValue: saleTotal,
    );
  }
}
