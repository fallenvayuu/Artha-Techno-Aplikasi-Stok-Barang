import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/services/app_update_service.dart';
import '../../../core/services/cloud_sync_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/update_banner.dart';
import '../../auth/providers/auth_provider.dart';
import '../../reports/presentation/reports_page.dart';
import '../../services/presentation/service_detail_page.dart';
import '../../services/presentation/service_form_page.dart';
import '../../services/presentation/widgets/service_card.dart';
import '../../services/providers/services_provider.dart';

/// Halaman utama (Beranda) aplikasi proses servis CV Artha Techno.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  Future<void> _refreshDashboard(BuildContext context, WidgetRef ref) async {
    final results = await Future.wait<Object?>([
      ref.read(cloudSyncServiceProvider).syncNow().then<Object?>((_) => null),
      ref
          .refresh(appUpdateProvider.future)
          .then<Object?>((info) => info)
          .catchError((_) => null),
    ]);

    if (!context.mounted) return;
    final updateInfo = results[1] as AppUpdateInfo?;
    if (updateInfo != null) {
      showAppSnackBar(
        context,
        'Pembaruan ${updateInfo.tagName} tersedia! Ketuk banner biru di atas.',
      );
    } else {
      showAppSnackBar(
        context,
        'Data tersinkron • Aplikasi sudah versi terbaru.',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final summaryAsync = ref.watch(serviceDashboardSummaryProvider);
    final alarmsAsync = ref.watch(activeServiceAlarmsProvider);
    final syncStatus = ref.watch(cloudSyncStatusProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppConstants.appName),
            if (user != null)
              Text(
                'Halo, ${user.name} (${UserRole.fromCode(user.role).label})',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: cs.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sinkronkan Data Servis',
            icon: syncStatus.syncing
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Icon(
                    syncStatus.available
                        ? Icons.cloud_done_outlined
                        : Icons.sync_rounded,
                  ),
            onPressed: syncStatus.syncing
                ? null
                : () => _refreshDashboard(context, ref),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _refreshDashboard(context, ref),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
          // Banner biru auto-update dari GitHub Releases
          const UpdateBannerCard(),

          // Banner peringatan bila ada servis lewat batas alarm
          summaryAsync.maybeWhen(
            data: (s) {
              if (s.overdueCount <= 0) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: AppTheme.dangerColor,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      ref.read(serviceListFilterProvider.notifier).state =
                          ServiceListFilter.lewatBatas;
                      ref.read(navIndexProvider.notifier).state = 1;
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.white,
                            size: 26,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${s.overdueCount} Servis Lewat Batas Alarm!',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 14.5,
                                  ),
                                ),
                                const Text(
                                  'Ketuk untuk melihat & segera hubungi customer',
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),

          // Tombol utama besar ramah satu tangan: Terima Servis Baru
          Material(
            color: cs.primary,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ServiceFormPage()),
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.add_task_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Terima Servis Baru',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                            ),
                          ),
                          SizedBox(height: 3),
                          Text(
                            'Alarm cek 2-3 hr otomatis & langsung muncul di 2 HP',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: Colors.white,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Aksi cepat: Laporan Servis & Jadwal Alarm
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    ref.read(navIndexProvider.notifier).state = 2;
                  },
                  icon: const Icon(Icons.alarm_rounded, size: 19),
                  label: const Text('Jadwal Alarm'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const ReportsPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.assessment_outlined, size: 19),
                  label: const Text('Laporan'),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          const Text(
            'Ringkasan Proses Servis',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 10),

          summaryAsync.when(
            loading: () => const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            ),
            error: (e, _) => Text('Gagal memuat ringkasan: $e'),
            data: (s) => Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Antri / Cek',
                        value: AppFormatters.number(s.waitingCheckCount),
                        subtitle: 'Alarm 2-3 hari',
                        icon: Icons.troubleshoot_rounded,
                        color: const Color(0xFF0369A1),
                        onTap: () {
                          ref.read(serviceListFilterProvider.notifier).state =
                              ServiceListFilter.prosesCek;
                          ref.read(navIndexProvider.notifier).state = 1;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pengerjaan',
                        value: AppFormatters.number(s.workingCount),
                        subtitle: 'Maks. 7 hari',
                        icon: Icons.build_rounded,
                        color: AppTheme.warningColor,
                        onTap: () {
                          ref.read(serviceListFilterProvider.notifier).state =
                              ServiceListFilter.pengerjaan;
                          ref.read(navIndexProvider.notifier).state = 1;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Siap Diambil',
                        value: AppFormatters.number(s.readyPickupCount),
                        subtitle: 'Maks. 1 bulan',
                        icon: Icons.task_alt_rounded,
                        color: AppTheme.successColor,
                        onTap: () {
                          ref.read(serviceListFilterProvider.notifier).state =
                              ServiceListFilter.selesai;
                          ref.read(navIndexProvider.notifier).state = 1;
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Lewat Batas',
                        value: AppFormatters.number(s.overdueCount),
                        subtitle: 'Perlu tindak lanjut',
                        icon: Icons.warning_amber_rounded,
                        color: AppTheme.dangerColor,
                        onTap: () {
                          ref.read(serviceListFilterProvider.notifier).state =
                              ServiceListFilter.lewatBatas;
                          ref.read(navIndexProvider.notifier).state = 1;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _MiniStat(
                          label: 'Masuk Hari Ini',
                          value: '${s.receivedTodayCount}',
                          color: cs.primary,
                        ),
                        _MiniStat(
                          label: 'Selesai Hari Ini',
                          value: '${s.completedTodayCount}',
                          color: AppTheme.successColor,
                        ),
                        _MiniStat(
                          label: 'Cancel Hari Ini',
                          value: '${s.cancelledTodayCount}',
                          color: AppTheme.dangerColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Prioritas Alarm Terdekat',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              TextButton(
                onPressed: () {
                  ref.read(navIndexProvider.notifier).state = 2;
                },
                child: const Text('Lihat Semua'),
              ),
            ],
          ),

          alarmsAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
            data: (alarms) {
              if (alarms.isEmpty) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Belum ada servis aktif dengan alarm. Ketuk "Terima Servis Baru" untuk mulai mencatat.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: cs.onSurfaceVariant),
                    ),
                  ),
                );
              }
              final topList = alarms.take(4).toList();
              return Column(
                children: [
                  for (var i = 0; i < topList.length; i++) ...[
                    if (i > 0) const SizedBox(height: 10),
                    ServiceCard(
                      order: topList[i].order,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                ServiceDetailPage(orderId: topList[i].order.id),
                          ),
                        );
                      },
                      onWhatsApp: () => contactCustomerViaWhatsApp(
                        context,
                        topList[i].order,
                      ),
                      onDelete: isAdmin
                          ? () async {
                              final ok = await showConfirmDialog(
                                context,
                                title: 'Hapus Servis?',
                                message:
                                    'Hapus ${topList[i].order.serviceCode} dari ke-2 HP?',
                                confirmLabel: 'Hapus',
                                destructive: true,
                              );
                              if (!ok) return;
                              await ServiceSyncHelper.deleteOrder(
                                ref: ref,
                                order: topList[i].order,
                              );
                              if (context.mounted) {
                                showAppSnackBar(
                                  context,
                                  'Data servis berhasil dihapus.',
                                );
                              }
                            }
                          : null,
                    ),
                  ],
                ],
              );
            },
          ),
        ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: color),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: color,
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: 11.5,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
        ),
      ],
    );
  }
}
