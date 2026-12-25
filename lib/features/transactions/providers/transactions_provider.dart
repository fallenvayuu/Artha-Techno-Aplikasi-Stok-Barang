import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/daos/transaction_dao.dart';
import '../../../core/database/database_provider.dart';

/// Stream riwayat transaksi satu barang.
final itemHistoryProvider =
    StreamProvider.family<List<StockTransactionDetail>, int>((ref, itemId) {
  return ref.watch(transactionDaoProvider).watchItemHistory(itemId);
});
