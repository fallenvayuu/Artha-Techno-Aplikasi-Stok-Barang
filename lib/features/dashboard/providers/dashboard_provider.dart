import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/daos/report_dao.dart';
import '../../../core/database/database_provider.dart';

/// Ringkasan metrik Dashboard yang dapat di-refresh setelah transaksi atau ubah barang.
final dashboardSummaryProvider = FutureProvider<DashboardSummary>((ref) {
  return ref.watch(reportDaoProvider).getDashboardSummary();
});
