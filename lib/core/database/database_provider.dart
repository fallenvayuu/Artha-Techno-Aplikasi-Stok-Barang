import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';
import 'daos/service_dao.dart';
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

final serviceDaoProvider = Provider<ServiceDao>((ref) {
  return ServiceDao(ref.watch(appDatabaseProvider));
});
