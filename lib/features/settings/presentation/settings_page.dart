import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/services/app_update_service.dart';
import '../../../core/services/cloud_sync_service.dart';
import '../../../core/services/native_alarm_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/service_alarm_helper.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/update_banner.dart';
import '../../auth/providers/auth_provider.dart';
import '../../reports/presentation/reports_page.dart';
import '../../services/presentation/widgets/tone_picker_sheet.dart';
import 'manage_users_page.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final notifEnabled = ref.watch(notificationsEnabledProvider);
    final defaultTone = ref.watch(defaultAlarmToneProvider);
    final brandAsync = ref.watch(deviceBrandInfoProvider);
    final syncStatus = ref.watch(cloudSyncStatusProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        children: [
          if (user != null)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: cs.primaryContainer,
                      child: Icon(
                        isAdmin
                            ? Icons.admin_panel_settings_rounded
                            : Icons.person_rounded,
                        size: 28,
                        color: cs.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isAdmin
                                ? 'Peran: Admin (akses penuh termasuk modal & hapus servis)'
                                : 'Peran: Karyawan (input & update proses servis)',
                            style: TextStyle(
                              color: cs.onSurfaceVariant,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          const SizedBox(height: 16),

          Text(
            'Akses & Laporan',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.assessment_outlined),
                  title: const Text('Laporan Servis (Excel & PDF)'),
                  subtitle: const Text(
                    'Rekap servis masuk, selesai, diambil, cancel & omzet',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ReportsPage()),
                    );
                  },
                ),
                const Divider(height: 1),
                if (isAdmin) ...[
                  ListTile(
                    leading: const Icon(Icons.manage_accounts_outlined),
                    title: const Text('Kelola Pengguna & PIN'),
                    subtitle: const Text(
                      'Tambah, ubah peran, aktif/nonaktif akun (sinkron cloud)',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ManageUsersPage(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                ],
                ListTile(
                  leading: const Icon(
                    Icons.logout_rounded,
                    color: AppTheme.dangerColor,
                  ),
                  title: const Text(
                    'Keluar / Ganti Akun',
                    style: TextStyle(
                      color: AppTheme.dangerColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () async {
                    final ok = await showConfirmDialog(
                      context,
                      title: 'Keluar Akun?',
                      message:
                          'Anda akan kembali ke layar Login PIN untuk masuk dengan akun lain.',
                      confirmLabel: 'Keluar',
                    );
                    if (ok) {
                      ref.read(currentUserProvider.notifier).logout();
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Text(
            'Sinkronisasi Firebase Real-Time',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              leading: Icon(
                syncStatus.available
                    ? Icons.cloud_done_outlined
                    : Icons.cloud_off_outlined,
                color: syncStatus.available
                    ? AppTheme.successColor
                    : cs.onSurfaceVariant,
              ),
              title: Text(
                syncStatus.syncing
                    ? 'Menyinkronkan data...'
                    : syncStatus.message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                syncStatus.lastSyncedAt != null
                    ? 'Terakhir sinkron: ${AppFormatters.dateTime(syncStatus.lastSyncedAt!)}'
                    : 'Input servisan otomatis muncul di ke-2 HP',
              ),
              trailing: syncStatus.syncing
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : IconButton(
                      tooltip: 'Sinkronkan Sekarang',
                      icon: const Icon(Icons.sync_rounded),
                      onPressed: () async {
                        await ref.read(cloudSyncServiceProvider).syncNow();
                        if (mounted) {
                          showAppSnackBar(
                            context,
                            'Sinkronisasi cloud selesai.',
                          );
                        }
                      },
                    ),
            ),
          ),

          const SizedBox(height: 18),

          Text(
            'Alarm & Notifikasi Pop-up',
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Alarm & Pop-up Latar Belakang'),
                  subtitle: const Text(
                    'Notifikasi cek 2-3 hr, pengerjaan 7 hr, ambil 1 bln & update servis di ke-2 HP',
                  ),
                  value: notifEnabled,
                  onChanged: (value) async {
                    await ref
                        .read(notificationsEnabledProvider.notifier)
                        .setEnabled(value);
                    if (value) {
                      final orders =
                          await ref.read(serviceDaoProvider).getActiveOrders();
                      await NotificationService.instance
                          .syncServiceAlarms(orders);
                    }
                    if (mounted) {
                      showAppSnackBar(
                        context,
                        value
                            ? 'Alarm & notifikasi pop-up diaktifkan.'
                            : 'Alarm & notifikasi pop-up dimatikan.',
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.music_note_rounded),
                  title: const Text('Nada Dering Alarm'),
                  subtitle: Text(
                    '${defaultTone.title} • Bawaan ${brandAsync.valueOrNull?.brand ?? 'HP'} / Audio Penyimpanan',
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
                      if (mounted) {
                        showAppSnackBar(
                          context,
                          'Nada alarm diganti ke "${picked.title}".',
                        );
                      }
                    }
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.alarm_rounded),
                  title: const Text('Cek Alarm Terlambat Sekarang'),
                  subtitle: const Text(
                    'Periksa servis yang melewati batas cek, pengerjaan, atau ambil',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final orders =
                        await ref.read(serviceDaoProvider).getActiveOrders();
                    final now = DateTime.now();
                    final overdue = orders
                        .map((o) =>
                            ServiceAlarmHelper.activeAlarmFor(o, now: now))
                        .whereType<ActiveServiceAlarm>()
                        .where((a) => a.isOverdue)
                        .toList();

                    if (overdue.isEmpty) {
                      if (mounted) {
                        showAppSnackBar(
                          context,
                          'Mantap! Tidak ada servis yang melewati jadwal alarm.',
                        );
                      }
                      return;
                    }
                    await NotificationService.instance
                        .showOverdueSummaryNow(overdue);
                    if (mounted) {
                      showAppSnackBar(
                        context,
                        'Ditemukan ${overdue.length} servis melewati jadwal alarm.',
                      );
                    }
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.system_update_rounded),
                  title: const Text('Cek Pembaruan Aplikasi'),
                  subtitle: Text(
                    'Versi terpasang: v${ref.watch(installedVersionProvider).valueOrNull ?? '1.0.0'} • GitHub Releases',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () async {
                    final info =
                        await AppUpdateService.instance.checkForUpdate();
                    if (!mounted) return;
                    if (info == null) {
                      showAppSnackBar(
                        context,
                        'Aplikasi sudah menggunakan versi terbaru.',
                      );
                    } else {
                      ref.invalidate(appUpdateProvider);
                      await showUpdateDialog(context, info);
                    }
                  },
                ),
                const Divider(height: 1),
                const ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text(AppConstants.appName),
                  subtitle: Text(
                    'Tracking Proses Servis & Alarm Otomatis\nDatabase SQLite (Drift) + Firebase Cloud Sync • Rupiah (IDR)',
                  ),
                  isThreeLine: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
