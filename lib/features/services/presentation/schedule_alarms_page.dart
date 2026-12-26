import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/service_alarm_helper.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/services_provider.dart';
import 'service_detail_page.dart';

/// Halaman jadwal alarm selesai terpadu:
/// - Alarm Cek (2-3 hari info customer)
/// - Alarm Pengerjaan (maksimal 7 hari / 1 minggu)
/// - Alarm Pengambilan (maksimal 1 bulan / 30 hari)
class ScheduleAlarmsPage extends ConsumerWidget {
  const ScheduleAlarmsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alarmsAsync = ref.watch(activeServiceAlarmsProvider);
    final user = ref.watch(currentUserProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal & Alarm'),
        actions: [
          IconButton(
            tooltip: 'Sinkron Ulang Alarm',
            icon: const Icon(Icons.alarm_on_rounded),
            onPressed: () async {
              final orders =
                  await ref.read(serviceDaoProvider).getActiveOrders();
              await NotificationService.instance.syncServiceAlarms(
                orders,
                showOverdueSummary: true,
                forceOverdueSummary: true,
              );
              if (context.mounted) {
                showAppSnackBar(
                  context,
                  'Semua jadwal alarm servis berhasil diperbarui.',
                );
              }
            },
          ),
          IconButton(
            tooltip: 'Tes Notifikasi Alarm',
            icon: const Icon(Icons.notifications_active_outlined),
            onPressed: () async {
              final role = user != null
                  ? UserRole.fromCode(user.role)
                  : UserRole.karyawan;
              await NotificationService.instance
                  .sendTestNotification(role: role);
              if (context.mounted) {
                showAppSnackBar(
                  context,
                  'Tes alarm dikirim. Cek banner di atas layar.',
                );
              }
            },
          ),
        ],
      ),
      body: alarmsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Gagal memuat jadwal: $err')),
        data: (alarms) {
          final now = DateTime.now();
          final overdue = alarms.where((a) => a.isOverdue).toList();
          final dueToday = alarms
              .where((a) => !a.isOverdue && a.isDueSoon)
              .toList();
          final upcomingWeek = alarms
              .where(
                (a) =>
                    !a.isOverdue &&
                    !a.isDueSoon &&
                    a.dueAt.difference(now).inDays <= 7,
              )
              .toList();
          final later = alarms
              .where(
                (a) =>
                    !a.isOverdue &&
                    !a.isDueSoon &&
                    a.dueAt.difference(now).inDays > 7,
              )
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 96),
            children: [
              // Ringkasan aturan alarm SOP
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: cs.primaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded,
                            color: cs.primary, size: 18),
                        const SizedBox(width: 6),
                        Text(
                          'Aturan Alarm Otomatis',
                          style: TextStyle(
                            color: cs.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '• Pengecekan: 2 hari (alarm) & batas 3 hari info customer\n'
                      '• Pengerjaan: maksimal 7 hari (1 minggu) harus selesai\n'
                      '• Pengambilan: maksimal 1 bulan (30 hari) setelah selesai',
                      style: TextStyle(fontSize: 12.2, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              if (alarms.isEmpty)
                const EmptyState(
                  icon: Icons.alarm_off_rounded,
                  title: 'Belum ada jadwal alarm aktif',
                  subtitle:
                      'Saat ada servisan masuk, alarm otomatis akan muncul di sini.',
                )
              else ...[
                if (overdue.isNotEmpty) ...[
                  _AlarmSectionHeader(
                    title: 'Lewat Batas Waktu (${overdue.length})',
                    color: AppTheme.dangerColor,
                  ),
                  ...overdue.map((a) => _AlarmTile(alarm: a)),
                  const SizedBox(height: 12),
                ],
                if (dueToday.isNotEmpty) ...[
                  _AlarmSectionHeader(
                    title: 'Segera ≤ 24 Jam (${dueToday.length})',
                    color: AppTheme.warningColor,
                  ),
                  ...dueToday.map((a) => _AlarmTile(alarm: a)),
                  const SizedBox(height: 12),
                ],
                if (upcomingWeek.isNotEmpty) ...[
                  _AlarmSectionHeader(
                    title: '7 Hari Ke Depan (${upcomingWeek.length})',
                    color: cs.primary,
                  ),
                  ...upcomingWeek.map((a) => _AlarmTile(alarm: a)),
                  const SizedBox(height: 12),
                ],
                if (later.isNotEmpty) ...[
                  _AlarmSectionHeader(
                    title: 'Mendatang (${later.length})',
                    color: AppTheme.successColor,
                  ),
                  ...later.map((a) => _AlarmTile(alarm: a)),
                ],
              ],
            ],
          );
        },
      ),
    );
  }
}

class _AlarmSectionHeader extends StatelessWidget {
  const _AlarmSectionHeader({required this.title, required this.color});
  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 2),
      child: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: 14,
          color: color,
        ),
      ),
    );
  }
}

class _AlarmTile extends ConsumerWidget {
  const _AlarmTile({required this.alarm});
  final ActiveServiceAlarm alarm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = alarm.order;
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => ServiceDetailPage(orderId: order.id),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: alarm.accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        alarm.isOverdue
                            ? Icons.warning_amber_rounded
                            : Icons.alarm_rounded,
                        color: alarm.accentColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.customerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14.5,
                            ),
                          ),
                          Text(
                            '${order.deviceType} ${order.brandModel} • ${order.serviceCode}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.2,
                              color: cs.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: alarm.accentColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        alarm.countdownText,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: alarm.accentColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${alarm.shortLabel}: ${AppFormatters.dateTime(alarm.dueAt)}',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.8,
                    color: alarm.accentColor,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: const Color(0xFF15803D),
                      ),
                      onPressed: () =>
                          contactCustomerViaWhatsApp(context, order),
                      icon: const Icon(Icons.chat_outlined, size: 16),
                      label: const Text('Info WA'),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                      ),
                      onPressed: () async {
                        final actor = ref.read(currentUserProvider);
                        if (actor == null) return;
                        final picked = await pickDateTime(
                          context,
                          initial: alarm.dueAt,
                        );
                        if (picked == null) return;
                        final result = await ref
                            .read(serviceDaoProvider)
                            .updateAlarmSchedule(
                              existing: order,
                              newAlarmAt: picked,
                              actor: actor,
                            );
                        await ServiceSyncHelper.afterOrderMutated(
                          ref: ref,
                          order: result.order,
                          log: result.log,
                          eventTitle: 'Jadwal Alarm Diubah',
                          actor: actor,
                        );
                        if (context.mounted) {
                          showAppSnackBar(context, 'Alarm diperbarui.');
                        }
                      },
                      icon: const Icon(Icons.edit_calendar_outlined, size: 16),
                      label: const Text('Ubah Alarm'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
