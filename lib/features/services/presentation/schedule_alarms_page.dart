import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/services/native_alarm_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/service_alarm_helper.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/providers/auth_provider.dart';
import '../providers/services_provider.dart';
import 'custom_alarm_form_page.dart';
import 'service_detail_page.dart';
import 'widgets/tone_picker_sheet.dart';

/// Halaman Jadwal & Alarm Lanjutan:
/// - Pengaturan nada dering alarm (audio penyimpanan & bawaan HP: Vivo/Oppo/Xiaomi/Tecno/Infinix/dll.)
/// - Alarm Lanjutan (pilih hari, tanggal, bulan, jam, pengulangan, nada dering khusus)
/// - Jadwal Alarm Otomatis Servis (Cek 2-3 hari, Pengerjaan 7 hari, Pengambilan 1 bulan)
class ScheduleAlarmsPage extends ConsumerWidget {
  const ScheduleAlarmsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alarmsAsync = ref.watch(activeServiceAlarmsProvider);
    final customAlarms = ref.watch(customAlarmsProvider);
    final defaultTone = ref.watch(defaultAlarmToneProvider);
    final brandAsync = ref.watch(deviceBrandInfoProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal & Alarm'),
        actions: [
          IconButton(
            tooltip: 'Sinkron Ulang Semua Alarm',
            icon: const Icon(Icons.alarm_on_rounded),
            onPressed: () async {
              final orders =
                  await ref.read(serviceDaoProvider).getActiveOrders();
              await NotificationService.instance.syncServiceAlarms(
                orders,
                showOverdueSummary: true,
                forceOverdueSummary: true,
              );
              await ref.read(customAlarmsProvider.notifier).reload();
              if (context.mounted) {
                showAppSnackBar(
                  context,
                  'Semua jadwal alarm servis berhasil diperbarui.',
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
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 100),
            children: [
              // Kartu Pengaturan Nada Dering Default Alarm (Vivo/Oppo/Xiaomi/Tecno/Infinix/Penyimpanan)
              Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: cs.primaryContainer,
                    child: Icon(Icons.music_note_rounded, color: cs.primary),
                  ),
                  title: const Text(
                    'Nada Dering Alarm',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(
                    '${defaultTone.title} • ${brandAsync.valueOrNull?.brand ?? 'Android'} / Penyimpanan Audio',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final picked = await showAlarmTonePickerSheet(
                      context,
                      currentUri: defaultTone.uri,
                    );
                    if (picked != null) {
                      await ref
                          .read(defaultAlarmToneProvider.notifier)
                          .setTone(picked);
                      final orders =
                          await ref.read(serviceDaoProvider).getActiveOrders();
                      await NotificationService.instance
                          .syncServiceAlarms(orders);
                      if (context.mounted) {
                        showAppSnackBar(
                          context,
                          'Nada alarm diganti ke "${picked.title}".',
                        );
                      }
                    }
                  },
                ),
              ),

              const SizedBox(height: 14),

              // Bagian Alarm Lanjutan (custom tanggal, bulan, jam, pengulangan, nada dering)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Alarm Lanjutan',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15.5),
                  ),
                  FilledButton.tonalIcon(
                    style: FilledButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      minimumSize: const Size(0, 36),
                    ),
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const CustomAlarmFormPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_alarm_rounded, size: 18),
                    label: const Text('Tambah Alarm'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (customAlarms.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      'Belum ada alarm lanjutan. Ketuk "Tambah Alarm" untuk mengatur '
                      'hari, tanggal, bulan, jam, pengulangan, serta nada dering pilihan.',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else
                ...customAlarms.map((alarm) => _CustomAlarmCard(alarm: alarm)),

              const SizedBox(height: 16),

              // Ringkasan aturan alarm SOP servis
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
                          'Alarm Otomatis Proses Servis',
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
                      '• Pengambilan: maksimal 1 bulan (30 hari) setelah selesai\n'
                      'Berbunyi di layar terkunci/mati memakai nada alarm di atas.',
                      style: TextStyle(fontSize: 12, height: 1.4),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              if (alarms.isEmpty)
                const EmptyState(
                  icon: Icons.alarm_off_rounded,
                  title: 'Belum ada alarm servis otomatis',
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

class _CustomAlarmCard extends ConsumerWidget {
  const _CustomAlarmCard({required this.alarm});
  final CustomAlarm alarm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cs = Theme.of(context).colorScheme;
    final timeText = DateFormat('HH:mm', 'id_ID').format(alarm.dateTime);
    final dateText =
        DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(alarm.nextTriggerAt);
    final defaultTone = ref.watch(defaultAlarmToneProvider);
    final toneLabel =
        alarm.toneUri.isEmpty ? defaultTone.title : alarm.toneTitle;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CustomAlarmFormPage(existing: alarm),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            timeText,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                              color: alarm.enabled
                                  ? cs.primary
                                  : cs.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: cs.secondaryContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              alarm.repeatLabel,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        alarm.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        '$dateText • Nada: $toneLabel',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11.8,
                          color: cs.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: alarm.enabled,
                  onChanged: (v) async {
                    await ref
                        .read(customAlarmsProvider.notifier)
                        .toggle(alarm, v);
                  },
                ),
                IconButton(
                  tooltip: 'Hapus Alarm',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: cs.error,
                    size: 20,
                  ),
                  onPressed: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: 'Hapus Alarm?',
                      message: 'Alarm "${alarm.title}" akan dihapus.',
                      confirmLabel: 'Hapus',
                      destructive: true,
                    );
                    if (ok) {
                      await ref
                          .read(customAlarmsProvider.notifier)
                          .remove(alarm.id);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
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
