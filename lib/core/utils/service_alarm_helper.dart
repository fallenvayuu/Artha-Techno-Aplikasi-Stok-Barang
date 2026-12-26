import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../database/app_database.dart';
import 'formatters.dart';

/// Informasi alarm aktif untuk satu unit servis.
class ActiveServiceAlarm {
  const ActiveServiceAlarm({
    required this.order,
    required this.kind,
    required this.title,
    required this.shortLabel,
    required this.dueAt,
    this.secondaryDueAt,
    required this.isOverdue,
    required this.isDueSoon,
    required this.countdownText,
  });

  final ServiceOrder order;
  final ServiceAlarmKind kind;
  final String title;
  final String shortLabel;
  final DateTime dueAt;
  final DateTime? secondaryDueAt;
  final bool isOverdue;
  final bool isDueSoon; // <= 24 jam sebelum tenggat
  final String countdownText;

  Color get accentColor {
    if (isOverdue) return const Color(0xFFB91C1C);
    if (isDueSoon) return const Color(0xFFD97706);
    switch (kind) {
      case ServiceAlarmKind.check:
        return const Color(0xFF0369A1);
      case ServiceAlarmKind.work:
        return const Color(0xFFB45309);
      case ServiceAlarmKind.pickup:
        return const Color(0xFF15803D);
    }
  }
}

/// Sumber kebenaran tunggal untuk warna, ikon, alarm otomatis, & pesan WhatsApp servis.
class ServiceAlarmHelper {
  ServiceAlarmHelper._();

  static Color statusColor(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.diterima:
        return const Color(0xFF1D4ED8);
      case ServiceStatus.prosesCek:
        return const Color(0xFF0369A1);
      case ServiceStatus.pengerjaan:
        return const Color(0xFFB45309);
      case ServiceStatus.selesai:
        return const Color(0xFF15803D);
      case ServiceStatus.sudahDiambil:
        return const Color(0xFF0F766E);
      case ServiceStatus.dibatalkan:
        return const Color(0xFFB91C1C);
    }
  }

  static IconData statusIcon(ServiceStatus status) {
    switch (status) {
      case ServiceStatus.diterima:
        return Icons.inbox_rounded;
      case ServiceStatus.prosesCek:
        return Icons.troubleshoot_rounded;
      case ServiceStatus.pengerjaan:
        return Icons.build_rounded;
      case ServiceStatus.selesai:
        return Icons.task_alt_rounded;
      case ServiceStatus.sudahDiambil:
        return Icons.handshake_rounded;
      case ServiceStatus.dibatalkan:
        return Icons.cancel_outlined;
    }
  }

  static IconData deviceIcon(String deviceType) {
    switch (ServiceDeviceType.fromCode(deviceType)) {
      case ServiceDeviceType.laptop:
        return Icons.laptop_mac_rounded;
      case ServiceDeviceType.komputer:
        return Icons.desktop_windows_rounded;
      case ServiceDeviceType.printer:
        return Icons.print_rounded;
      case ServiceDeviceType.lainnya:
        return Icons.devices_other_rounded;
    }
  }

  /// Menghitung alarm aktif berdasarkan status unit servis saat ini.
  static ActiveServiceAlarm? activeAlarmFor(
    ServiceOrder order, {
    DateTime? now,
  }) {
    final current = now ?? DateTime.now();
    final status = ServiceStatus.fromCode(order.status);

    switch (status) {
      case ServiceStatus.diterima:
      case ServiceStatus.prosesCek:
        final due = order.checkAlarmAt ??
            order.receivedAt.add(
              const Duration(days: AppConstants.checkAlarmDays),
            );
        final followup = order.checkFollowupAt ??
            order.receivedAt.add(
              const Duration(days: AppConstants.checkFollowupDays),
            );
        return _buildAlarm(
          order: order,
          kind: ServiceAlarmKind.check,
          title: 'Segera info hasil cek ke customer (2-3 hari)',
          shortLabel: 'Info Cek',
          dueAt: due,
          secondaryDueAt: followup,
          now: current,
        );

      case ServiceStatus.pengerjaan:
        final base = order.workStartedAt ?? order.receivedAt;
        final due = order.workDeadlineAt ??
            base.add(const Duration(days: AppConstants.workDeadlineDays));
        return _buildAlarm(
          order: order,
          kind: ServiceAlarmKind.work,
          title: 'Batas pengerjaan selesai (maks. 1 minggu)',
          shortLabel: 'Target Selesai',
          dueAt: due,
          now: current,
        );

      case ServiceStatus.selesai:
        final base = order.completedAt ?? order.updatedAt;
        final due = order.pickupDeadlineAt ??
            base.add(const Duration(days: AppConstants.pickupDeadlineDays));
        return _buildAlarm(
          order: order,
          kind: ServiceAlarmKind.pickup,
          title: 'Batas pengambilan unit (maks. 1 bulan)',
          shortLabel: 'Batas Ambil',
          dueAt: due,
          now: current,
        );

      case ServiceStatus.sudahDiambil:
      case ServiceStatus.dibatalkan:
        return null;
    }
  }

  static ActiveServiceAlarm _buildAlarm({
    required ServiceOrder order,
    required ServiceAlarmKind kind,
    required String title,
    required String shortLabel,
    required DateTime dueAt,
    DateTime? secondaryDueAt,
    required DateTime now,
  }) {
    final diff = dueAt.difference(now);
    final isOverdue = diff.isNegative;
    final isDueSoon = !isOverdue && diff.inHours <= 24;

    return ActiveServiceAlarm(
      order: order,
      kind: kind,
      title: title,
      shortLabel: shortLabel,
      dueAt: dueAt,
      secondaryDueAt: secondaryDueAt,
      isOverdue: isOverdue,
      isDueSoon: isDueSoon,
      countdownText: formatCountdown(diff),
    );
  }

  static String formatCountdown(Duration diff) {
    if (diff.isNegative) {
      final abs = diff.abs();
      if (abs.inDays >= 1) return 'Lewat ${abs.inDays} hari';
      if (abs.inHours >= 1) return 'Lewat ${abs.inHours} jam';
      return 'Lewat ${abs.inMinutes.clamp(1, 59)} mnt';
    }
    if (diff.inDays >= 1) {
      final extraHours = diff.inHours % 24;
      if (diff.inDays <= 2 && extraHours > 0) {
        return '${diff.inDays} hr $extraHours jam lagi';
      }
      return '${diff.inDays} hari lagi';
    }
    if (diff.inHours >= 1) {
      return '${diff.inHours} jam lagi';
    }
    return diff.inMinutes <= 1 ? 'Segera (<1 mnt)' : '${diff.inMinutes} mnt lagi';
  }

  /// Membuat draf pesan WhatsApp sopan berbahasa Indonesia sesuai status servis.
  static String buildWhatsAppMessage(ServiceOrder order) {
    final status = ServiceStatus.fromCode(order.status);
    final unit = '${order.deviceType} ${order.brandModel}'.trim();
    final header = 'Halo Kak ${order.customerName},\n'
        'Update dari *${AppConstants.appName}* untuk servis unit *$unit* (Kode: *${order.serviceCode}*):';

    switch (status) {
      case ServiceStatus.diterima:
      case ServiceStatus.prosesCek:
        final diagLine = order.diagnosis.trim().isNotEmpty
            ? '\nHasil cek sementara: ${order.diagnosis.trim()}'
            : '';
        final estLine = order.estimatedCost > 0
            ? '\nEstimasi biaya: *${AppFormatters.rupiah(order.estimatedCost)}*'
            : '';
        return '$header\n'
            'Saat ini unit sedang dalam tahap *${status.label}*.$diagLine$estLine\n'
            'Mohon konfirmasinya ya Kak untuk proses selanjutnya. Terima kasih 🙏';

      case ServiceStatus.pengerjaan:
        final due = order.workDeadlineAt ??
            (order.workStartedAt ?? order.receivedAt)
                .add(const Duration(days: AppConstants.workDeadlineDays));
        final estLine = order.estimatedCost > 0
            ? '\nEstimasi biaya: *${AppFormatters.rupiah(order.estimatedCost)}*'
            : '';
        return '$header\n'
            'Unit saat ini sedang dalam tahap *Pengerjaan*.$estLine\n'
            'Target selesai: *${AppFormatters.dateTime(due)}*.\n'
            'Kami kabari kembali begitu unit selesai ya Kak. Terima kasih 🙏';

      case ServiceStatus.selesai:
        final total = order.finalCost > 0 ? order.finalCost : order.estimatedCost;
        final totalLine = total > 0
            ? '\nTotal biaya servis: *${AppFormatters.rupiah(total)}*'
            : '';
        final pickup = order.pickupDeadlineAt ??
            (order.completedAt ?? order.updatedAt)
                .add(const Duration(days: AppConstants.pickupDeadlineDays));
        return '$header\n'
            'Kabar baik, servis unit sudah *SELESAI* dan siap diambil di toko.$totalLine\n'
            'Mohon diambil maksimal sebelum *${AppFormatters.date(pickup)}* (batas 1 bulan).\n'
            'Terima kasih telah mempercayakan unit Anda di ${AppConstants.appName} 🙏';

      case ServiceStatus.sudahDiambil:
        return '$header\n'
            'Terima kasih sudah mengambil unit di ${AppConstants.appName}. '
            'Semoga unitnya lancar kembali dan jangan ragu menghubungi kami jika butuh bantuan 🙏';

      case ServiceStatus.dibatalkan:
        final reason = order.cancelReason.trim().isNotEmpty
            ? order.cancelReason.trim()
            : 'Permintaan pembatalan';
        return '$header\n'
            'Status servis saat ini *Dibatalkan (Cancel)* dengan alasan: *$reason*.\n'
            'Silakan hubungi kami untuk informasi pengambilan unit. Terima kasih 🙏';
    }
  }
}
