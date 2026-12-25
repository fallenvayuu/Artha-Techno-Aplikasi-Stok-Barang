import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'daos/item_dao.dart';
import 'daos/report_dao.dart';
import 'daos/transaction_dao.dart';
import 'daos/user_dao.dart';

/// Provider tunggal untuk instance database Drift.
/// Dapat di-invalidate setelah proses Restore database agar koneksi dibuka ulang.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(() {
    db.close();
  });
  return db;
});

final userDaoProvider = Provider<UserDao>((ref) {
  return UserDao(ref.watch(appDatabaseProvider));
});

final itemDaoProvider = Provider<ItemDao>((ref) {
  return ItemDao(ref.watch(appDatabaseProvider));
});

final transactionDaoProvider = Provider<TransactionDao>((ref) {
  return TransactionDao(ref.watch(appDatabaseProvider));
});

final reportDaoProvider = Provider<ReportDao>((ref) {
  return ReportDao(ref.watch(appDatabaseProvider));
});
