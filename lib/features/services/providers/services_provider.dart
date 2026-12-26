import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/database/daos/service_dao.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/services/background_monitor_service.dart';
import '../../../core/services/cloud_sync_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/utils/service_alarm_helper.dart';
import '../../../core/widgets/confirm_dialog.dart';

/// Filter status & pencarian di tab Daftar Servis.
enum ServiceListFilter {
  semua('Semua'),
  lewatBatas('Lewat Batas'),
  diterima('Diterima'),
  prosesCek('Proses Cek'),
  pengerjaan('Pengerjaan'),
  selesai('Selesai'),
  sudahDiambil('Sudah Diambil'),
  dibatalkan('Cancel');

  const ServiceListFilter(this.label);
  final String label;
}

final serviceSearchQueryProvider = StateProvider<String>((ref) => '');
final serviceListFilterProvider =
    StateProvider<ServiceListFilter>((ref) => ServiceListFilter.semua);

/// Stream seluruh data servis dari Drift SQLite (otomatis terupdate lokal & cloud!).
final allServiceOrdersProvider = StreamProvider<List<ServiceOrder>>((ref) {
  return ref.watch(serviceDaoProvider).watchAllOrders();
});

/// Stream satu order servis berdasarkan ID lokal.
final serviceOrderByIdProvider =
    StreamProvider.family<ServiceOrder?, int>((ref, id) {
  return ref.watch(serviceDaoProvider).watchOrderById(id);
});

/// Stream log perubahan status berdasarkan UUID order.
final serviceLogsByUuidProvider =
    StreamProvider.family<List<ServiceLog>, String>((ref, orderUuid) {
  return ref.watch(serviceDaoProvider).watchLogsForOrderUuid(orderUuid);
});

/// Ringkasan statistik Beranda yang otomatis mengikuti stream database.
final serviceDashboardSummaryProvider =
    Provider<AsyncValue<ServiceDashboardSummary>>((ref) {
  return ref.watch(allServiceOrdersProvider).whenData((orders) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    bool isToday(DateTime? dt) =>
        dt != null &&
        dt.year == today.year &&
        dt.month == today.month &&
        dt.day == today.day;

    var waitingCheck = 0;
    var working = 0;
    var readyPickup = 0;
    var overdue = 0;
    var receivedToday = 0;
    var completedToday = 0;
    var cancelledToday = 0;
    var pickedUp = 0;

    for (final order in orders) {
      final status = ServiceStatus.fromCode(order.status);
      if (status.isCheckingPhase) waitingCheck++;
      if (status == ServiceStatus.pengerjaan) working++;
      if (status == ServiceStatus.selesai) readyPickup++;
      if (status == ServiceStatus.sudahDiambil) pickedUp++;

      if (isToday(order.receivedAt)) receivedToday++;
      if (isToday(order.completedAt)) completedToday++;
      if (isToday(order.cancelledAt)) cancelledToday++;

      final alarm = ServiceAlarmHelper.activeAlarmFor(order, now: now);
      if (alarm != null && alarm.isOverdue) {
        overdue++;
      }
    }

    return ServiceDashboardSummary(
      waitingCheckCount: waitingCheck,
      workingCount: working,
      readyPickupCount: readyPickup,
      overdueCount: overdue,
      receivedTodayCount: receivedToday,
      completedTodayCount: completedToday,
      cancelledTodayCount: cancelledToday,
      pickedUpCount: pickedUp,
    );
  });
});

/// Daftar seluruh alarm aktif diurutkan dari yang paling mendesak (overdue paling atas).
final activeServiceAlarmsProvider =
    Provider<AsyncValue<List<ActiveServiceAlarm>>>((ref) {
  return ref.watch(allServiceOrdersProvider).whenData((orders) {
    final now = DateTime.now();
    final list = <ActiveServiceAlarm>[];
    for (final order in orders) {
      final alarm = ServiceAlarmHelper.activeAlarmFor(order, now: now);
      if (alarm != null) list.add(alarm);
    }
    list.sort((a, b) => a.dueAt.compareTo(b.dueAt));
    return list;
  });
});

/// Helper sinkronisasi lokal -> alarm Android -> cloud Firebase -> notifikasi pop-up instan.
class ServiceSyncHelper {
  ServiceSyncHelper._();

  static Future<void> afterOrderMutated({
    required WidgetRef ref,
    required ServiceOrder order,
    required ServiceLog log,
    required String eventTitle,
    required User actor,
    String? extraNote,
  }) async {
    final dao = ref.read(serviceDaoProvider);
    final active = await dao.getActiveOrders();
    await NotificationService.instance.syncServiceAlarms(active);

    // Pop-up instan lokal di HP ini (tanpa delay menunggu internet!).
    unawaited(
      NotificationService.instance.showServiceEventNotification(
        order: order,
        eventTitle: eventTitle,
        actorLabel: '${actor.name} (${UserRole.fromCode(actor.role).label})',
        extraNote: extraNote,
      ),
    );

    // Kirim real-time ke Firebase Firestore agar langsung muncul di HP ke-2!
    final sync = ref.read(cloudSyncServiceProvider);
    unawaited(
      sync.pushOrder(order).then((_) => sync.pushLog(log)),
    );
  }

  static Future<void> deleteOrder({
    required WidgetRef ref,
    required ServiceOrder order,
  }) async {
    final dao = ref.read(serviceDaoProvider);
    await dao.deleteOrderById(order.id);
    final active = await dao.getActiveOrders();
    await NotificationService.instance.syncServiceAlarms(active);
    unawaited(
      ref.read(cloudSyncServiceProvider).deleteOrderRemote(order.syncUuid),
    );
  }
}

/// Membuka WhatsApp ke customer dengan pesan otomatis, atau menyalin ke clipboard jika WA tidak tersedia.
Future<void> contactCustomerViaWhatsApp(
  BuildContext context,
  ServiceOrder order,
) async {
  final message = ServiceAlarmHelper.buildWhatsAppMessage(order);
  final phone = order.customerPhone.trim();

  if (phone.isEmpty) {
    await Clipboard.setData(ClipboardData(text: message));
    if (context.mounted) {
      showAppSnackBar(
        context,
        'Nomor HP belum diisi. Draf pesan sudah disalin ke clipboard.',
      );
    }
    return;
  }

  final opened = await BackgroundMonitorService.openWhatsApp(
    phone: phone,
    message: message,
  );
  if (!opened) {
    await Clipboard.setData(ClipboardData(text: '$phone\n\n$message'));
    if (context.mounted) {
      showAppSnackBar(
        context,
        'WhatsApp tidak terbuka. Nomor & pesan disalin ke clipboard.',
      );
    }
  }
}

/// Picker tanggal & jam gabungan yang praktis dipakai satu tangan.
Future<DateTime?> pickDateTime(
  BuildContext context, {
  required DateTime initial,
  DateTime? firstDate,
  DateTime? lastDate,
}) async {
  final now = DateTime.now();
  final pickedDate = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: firstDate ?? DateTime(now.year - 2),
    lastDate: lastDate ?? DateTime(now.year + 3),
    locale: const Locale('id', 'ID'),
  );
  if (pickedDate == null || !context.mounted) return null;

  final pickedTime = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
    builder: (ctx, child) => MediaQuery(
      data: MediaQuery.of(ctx).copyWith(alwaysUse24HourFormat: true),
      child: child ?? const SizedBox.shrink(),
    ),
  );
  if (pickedTime == null) {
    return DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      initial.hour,
      initial.minute,
    );
  }
  return DateTime(
    pickedDate.year,
    pickedDate.month,
    pickedDate.day,
    pickedTime.hour,
    pickedTime.minute,
  );
}
