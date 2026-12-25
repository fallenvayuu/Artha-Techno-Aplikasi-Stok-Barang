import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/daos/report_dao.dart';
import '../../../core/database/database_provider.dart';

/// Filter rentang tanggal & jenis transaksi untuk halaman Laporan.
class ReportFilter {
  const ReportFilter({
    required this.startDate,
    required this.endDate,
    this.type,
  });

  final DateTime startDate;
  final DateTime endDate;
  final TransactionType? type;

  ReportFilter copyWith({
    DateTime? startDate,
    DateTime? endDate,
    TransactionType? type,
    bool clearType = false,
  }) {
    return ReportFilter(
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      type: clearType ? null : (type ?? this.type),
    );
  }
}

final reportFilterProvider = StateProvider<ReportFilter>((ref) {
  final now = DateTime.now();
  return ReportFilter(
    startDate: DateTime(now.year, now.month, 1),
    endDate: DateTime(now.year, now.month, now.day),
  );
});

final reportSummaryProvider = FutureProvider<ReportSummary>((ref) {
  final filter = ref.watch(reportFilterProvider);
  return ref.watch(reportDaoProvider).getReport(
        startDate: filter.startDate,
        endDate: filter.endDate,
        filterType: filter.type,
      );
});
