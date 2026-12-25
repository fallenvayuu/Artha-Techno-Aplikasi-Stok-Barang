import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/app_database.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/update_banner.dart';
import '../../../core/services/app_update_service.dart';
import '../../auth/providers/auth_provider.dart';
import '../../items/presentation/item_detail_page.dart';
import '../../items/presentation/item_form_page.dart';
import '../../scanner/presentation/barcode_scanner_page.dart';
import '../../scanner/presentation/widgets/manual_barcode_dialog.dart';
import '../providers/dashboard_provider.dart';

class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(AppConstants.appName),
            if (user != null)
              Text(
                'Halo, ${user.name} (${UserRole.fromCode(user.role).label})',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: cs.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Input Barcode Manual',
            icon: const Icon(Icons.keyboard_alt_outlined),
            onPressed: () async {
              final code = await showManualBarcodeDialog(context);
              if (code != null && context.mounted) {
                await handleScannedBarcode(context, ref, code);
              }
            },
          ),
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              ref.invalidate(dashboardSummaryProvider);
              ref.invalidate(appUpdateProvider);
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(dashboardSummaryProvider);
          ref.invalidate(appUpdateProvider);
          await ref.read(dashboardSummaryProvider.future);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
          children: [
            // Banner biru "Pembaruan tersedia" dari GitHub Releases
            const UpdateBannerCard(),

            // Tombol scan barcode besar (fitur utama)
            Material(
              color: cs.primary,
              borderRadius: BorderRadius.circular(20),
              elevation: 0,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => openMainBarcodeScanner(context, ref),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 22,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.qr_code_scanner_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Scan Barcode Barang',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Ketuk untuk cek stok, masuk/keluar, atau tambah barang baru',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Aksi cepat satu tangan
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const ItemFormPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add_box_outlined),
                    label: const Text('Barang Baru'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final code = await showManualBarcodeDialog(context);
                      if (code != null && context.mounted) {
                        await handleScannedBarcode(context, ref, code);
                      }
                    },
                    icon: const Icon(Icons.dialpad_rounded),
                    label: const Text('Input Manual'),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            summaryAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (err, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Gagal memuat ringkasan: $err'),
                ),
              ),
              data: (summary) => Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ringkasan Stok',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Total Unit Stok',
                          value: AppFormatters.number(summary.totalStockUnits),
                          subtitle:
                              '${AppFormatters.number(summary.totalItemTypes)} jenis barang',
                          icon: Icons.inventory_2_rounded,
                          accentColor: cs.primary,
                          onTap: () {
                            ref.read(navIndexProvider.notifier).state = 1;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Stok Menipis',
                          value: AppFormatters.number(
                            summary.lowStockItems.length,
                          ),
                          subtitle: 'Perlu restok segera',
                          icon: Icons.warning_amber_rounded,
                          accentColor: AppTheme.warningColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          label: 'Masuk Hari Ini',
                          value: '+${AppFormatters.number(summary.todayInUnits)}',
                          subtitle: '${summary.todayInCount} transaksi',
                          icon: Icons.arrow_downward_rounded,
                          accentColor: AppTheme.successColor,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _StatCard(
                          label: 'Keluar Hari Ini',
                          value:
                              '-${AppFormatters.number(summary.todayOutUnits)}',
                          subtitle: '${summary.todayOutCount} transaksi',
                          icon: Icons.arrow_upward_rounded,
                          accentColor: AppTheme.dangerColor,
                        ),
                      ),
                    ],
                  ),
                  if (isAdmin) ...[
                    const SizedBox(height: 10),
                    Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              cs.primaryContainer.withValues(alpha: 0.7),
                          child: Icon(
                            Icons.account_balance_wallet_outlined,
                            color: cs.primary,
                          ),
                        ),
                        title: const Text(
                          'Estimasi Nilai Modal Stok',
                          style: TextStyle(fontSize: 13),
                        ),
                        subtitle: Text(
                          AppFormatters.rupiah(summary.totalInventoryValue),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: cs.primary,
                          ),
                        ),
                        trailing: const Chip(
                          label: Text(
                            'Admin',
                            style: TextStyle(fontSize: 11),
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),

                  // Stok menipis
                  _SectionHeader(
                    title: 'Stok Menipis (${summary.lowStockItems.length})',
                    icon: Icons.warning_amber_rounded,
                    color: AppTheme.warningColor,
                  ),
                  const SizedBox(height: 8),
                  if (summary.lowStockItems.isEmpty)
                    const _InlineEmptyBanner(
                      text: 'Semua stok barang masih di atas batas minimum.',
                      icon: Icons.check_circle_outline_rounded,
                    )
                  else
                    ...summary.lowStockItems.take(5).map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _AlertItemTile(
                              item: item,
                              badgeText:
                                  'Sisa ${item.stock} (min ${item.minStock})',
                              badgeColor: item.stock == 0
                                  ? AppTheme.dangerColor
                                  : AppTheme.warningColor,
                              onTap: () => _openDetail(context, ref, item.id),
                            ),
                          ),
                        ),

                  const SizedBox(height: 20),

                  // Garansi / expired hampir habis
                  _SectionHeader(
                    title:
                        'Garansi / Expired ≤ ${AppConstants.expiryWarningDays} Hari (${summary.expiringSoonItems.length})',
                    icon: Icons.event_busy_rounded,
                    color: AppTheme.dangerColor,
                  ),
                  const SizedBox(height: 8),
                  if (summary.expiringSoonItems.isEmpty)
                    const _InlineEmptyBanner(
                      text:
                          'Tidak ada barang dengan garansi atau expired yang hampir habis.',
                      icon: Icons.verified_user_outlined,
                    )
                  else
                    ...summary.expiringSoonItems.take(5).map((item) {
                      final expiry = item.expiryDate!;
                      final today = DateTime.now();
                      final diffDays = DateTime(expiry.year, expiry.month, expiry.day)
                          .difference(
                            DateTime(today.year, today.month, today.day),
                          )
                          .inDays;
                      final badge = diffDays < 0
                          ? 'Lewat ${diffDays.abs()} hr'
                          : (diffDays == 0 ? 'Hari ini' : '$diffDays hr lagi');
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: _AlertItemTile(
                          item: item,
                          badgeText: badge,
                          badgeColor: diffDays <= 7
                              ? AppTheme.dangerColor
                              : AppTheme.warningColor,
                          subtitleExtra:
                              'Exp: ${AppFormatters.date(expiry)}',
                          onTap: () => _openDetail(context, ref, item.id),
                        ),
                      );
                    }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openDetail(
    BuildContext context,
    WidgetRef ref,
    int itemId,
  ) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ItemDetailPage(itemId: itemId)),
    );
    ref.invalidate(dashboardSummaryProvider);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    this.onTap,
  });

  final String label;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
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
                      color: accentColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: accentColor),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.icon,
    required this.color,
  });

  final String title;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 19, color: color),
        const SizedBox(width: 6),
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
      ],
    );
  }
}

class _InlineEmptyBanner extends StatelessWidget {
  const _InlineEmptyBanner({
    required this.text,
    required this.icon,
  });

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.successColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AlertItemTile extends StatelessWidget {
  const _AlertItemTile({
    required this.item,
    required this.badgeText,
    required this.badgeColor,
    this.subtitleExtra,
    required this.onTap,
  });

  final Item item;
  final String badgeText;
  final Color badgeColor;
  final String? subtitleExtra;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        onTap: onTap,
        title: Text(
          item.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          subtitleExtra != null
              ? '${item.category} • ${item.barcode} • $subtitleExtra'
              : '${item.category} • ${item.barcode}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 12),
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            badgeText,
            style: TextStyle(
              color: badgeColor,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}
