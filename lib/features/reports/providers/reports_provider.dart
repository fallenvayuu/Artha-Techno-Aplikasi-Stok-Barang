import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

/// Ringkasan laporan servis per rentang tanggal.
class ServiceReportSummary {
  const ServiceReportSummary({
    required this.range,
    required this.orders,
    required this.totalCount,
    required this.completedCount,
    required this.pickedUpCount,
    required this.cancelledCount,
    required this.activeCount,
    required this.totalRevenue,
    required this.totalInternalCost,
  });

  final DateTimeRange range;
  final List<ServiceOrder> orders;
  final int totalCount;
  final int completedCount;
  final int pickedUpCount;
  final int cancelledCount;
  final int activeCount;
  final int totalRevenue;
  final int totalInternalCost;

  int get estimatedProfit => totalRevenue - totalInternalCost;
}

final reportDateRangeProvider = StateProvider<DateTimeRange>((ref) {
  final now = DateTime.now();
  return DateTimeRange(
    start: DateTime(now.year, now.month, 1),
    end: DateTime(now.year, now.month, now.day),
  );
});

final serviceReportSummaryProvider =
    FutureProvider<ServiceReportSummary>((ref) async {
  final range = ref.watch(reportDateRangeProvider);
  final orders = await ref.watch(serviceDaoProvider).getOrdersInRange(
        start: range.start,
        end: range.end,
      );

  var completed = 0;
  var pickedUp = 0;
  var cancelled = 0;
  var active = 0;
  var revenue = 0;
  var internalCost = 0;

  for (final o in orders) {
    final status = ServiceStatus.fromCode(o.status);
    if (status.isActive) active++;
    if (status == ServiceStatus.selesai) completed++;
    if (status == ServiceStatus.sudahDiambil) {
      pickedUp++;
      revenue += o.finalCost > 0 ? o.finalCost : o.estimatedCost;
      internalCost += o.internalCost;
    } else if (status == ServiceStatus.selesai) {
      revenue += o.finalCost > 0 ? o.finalCost : o.estimatedCost;
      internalCost += o.internalCost;
    }
    if (status == ServiceStatus.dibatalkan) cancelled++;
  }

  return ServiceReportSummary(
    range: range,
    orders: orders,
    totalCount: orders.length,
    completedCount: completed,
    pickedUpCount: pickedUp,
    cancelledCount: cancelled,
    activeCount: active,
    totalRevenue: revenue,
    totalInternalCost: internalCost,
  );
});
