import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/services/cloud_sync_service.dart';
import '../../../core/services/notification_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../auth/providers/auth_provider.dart';
import '../../dashboard/providers/dashboard_provider.dart';
import '../../reports/providers/reports_provider.dart';
import '../../transactions/presentation/stock_correction_form_page.dart';
import '../../transactions/presentation/stock_in_form_page.dart';
import '../../transactions/presentation/stock_out_form_page.dart';
import '../../transactions/presentation/widgets/transaction_tile.dart';
import '../../transactions/providers/transactions_provider.dart';
import '../providers/items_provider.dart';
import 'item_form_page.dart';
import 'widgets/serial_number_sheet.dart';

class ItemDetailPage extends ConsumerWidget {
  const ItemDetailPage({super.key, required this.itemId});

  final int itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final itemAsync = ref.watch(itemDetailProvider(itemId));
    final serialsAsync = ref.watch(itemSerialNumbersProvider(itemId));
    final historyAsync = ref.watch(itemHistoryProvider(itemId));
    final isAdmin = ref.watch(isAdminProvider);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return itemAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: const Text('Detail Barang')),
        body: Center(child: Text('Gagal memuat barang: $err')),
      ),
      data: (item) {
        if (item == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Detail Barang')),
            body: const Center(child: Text('Data barang tidak ditemukan.')),
          );
        }

        final category = ItemCategory.fromCode(item.category);
        final isLowStock = item.stock <= item.minStock;
        final stockColor = item.stock == 0
            ? AppTheme.dangerColor
            : (isLowStock ? AppTheme.warningColor : AppTheme.successColor);
        final hasPhoto = item.photoPath != null &&
            item.photoPath!.isNotEmpty &&
            File(item.photoPath!).existsSync();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Barang'),
            actions: [
              IconButton(
                tooltip: 'Koreksi Stok',
                icon: const Icon(Icons.tune_rounded),
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => StockCorrectionFormPage(item: item),
                    ),
                  );
                  ref.invalidate(dashboardSummaryProvider);
                },
              ),
              IconButton(
                tooltip: 'Edit Barang',
                icon: const Icon(Icons.edit_outlined),
                onPressed: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ItemFormPage(existingItem: item),
                    ),
                  );
                  ref.invalidate(dashboardSummaryProvider);
                },
              ),
              if (isAdmin)
                IconButton(
                  tooltip: 'Hapus Barang',
                  icon: Icon(
                    Icons.delete_outline_rounded,
                    color: cs.error,
                  ),
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: 'Hapus Barang?',
                      message:
                          'Hapus "${item.name}" (${item.barcode}, stok ${item.stock} unit)?\n\nFoto, nomor seri, dan riwayat transaksi barang ini juga akan terhapus di semua HP.',
                      confirmLabel: 'Hapus',
                      destructive: true,
                    );
                    if (!confirmed) return;

                    final dao = ref.read(itemDaoProvider);
                    final deletedBarcode = await dao.deleteItemById(item.id);
                    if (deletedBarcode != null) {
                      unawaited(
                        ref
                            .read(cloudSyncServiceProvider)
                            .deleteItemRemote(deletedBarcode),
                      );
                      final remaining = await dao.getAllItems();
                      unawaited(
                        NotificationService.instance
                            .syncWarrantyReminders(remaining),
                      );
                    }
                    ref.invalidate(dashboardSummaryProvider);
                    ref.invalidate(reportSummaryProvider);
                    if (context.mounted) {
                      showAppSnackBar(
                        context,
                        'Barang "${item.name}" berhasil dihapus.',
                      );
                      Navigator.of(context).pop(true);
                    }
                  },
                ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            children: [
              // Kartu Header Utama
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (hasPhoto) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: AspectRatio(
                            aspectRatio: 16 / 9,
                            child: Image.file(
                              File(item.photoPath!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _TagChip(
                            label: item.category,
                            color: cs.primary,
                          ),
                          _TagChip(
                            label: item.condition,
                            color: item.condition == ItemCondition.rusak.code
                                ? AppTheme.dangerColor
                                : cs.secondary,
                          ),
                          if (isLowStock)
                            _TagChip(
                              label:
                                  item.stock == 0 ? 'Stok Habis' : 'Stok Menipis',
                              color: item.stock == 0
                                  ? AppTheme.dangerColor
                                  : AppTheme.warningColor,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.name,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (item.brand.isNotEmpty || item.modelType.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            [item.brand, item.modelType]
                                .where((e) => e.isNotEmpty)
                                .join(' • '),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: cs.onSurfaceVariant,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      const SizedBox(height: 14),
                      // Ringkasan stok & harga
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: cs.surfaceContainerHighest.withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Harga Jual',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: cs.onSurfaceVariant,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    AppFormatters.rupiah(item.salePrice),
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: cs.primary,
                                    ),
                                  ),
                                  if (isAdmin) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Harga Beli: ${AppFormatters.rupiah(item.purchasePrice)}',
                                      style: theme.textTheme.bodySmall?.copyWith(
                                        color: cs.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 46,
                              color: cs.outlineVariant,
                            ),
                            const SizedBox(width: 16),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  'Jumlah Stok',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  '${item.stock}',
                                  style: theme.textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.w900,
                                    color: stockColor,
                                  ),
                                ),
                                Text(
                                  'Min: ${item.minStock}',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: cs.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Tombol aksi cepat Barang Masuk & Barang Keluar
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.successColor,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () async {
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => StockInFormPage(item: item),
                          ),
                        );
                        ref.invalidate(dashboardSummaryProvider);
                      },
                      icon: const Icon(Icons.arrow_downward_rounded),
                      label: const Text('Barang Masuk'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: item.stock > 0
                            ? AppTheme.dangerColor
                            : cs.outline,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: item.stock > 0
                          ? () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => StockOutFormPage(item: item),
                                ),
                              );
                              ref.invalidate(dashboardSummaryProvider);
                            }
                          : null,
                      icon: const Icon(Icons.arrow_upward_rounded),
                      label: const Text('Barang Keluar'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Informasi Lengkap Barang
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informasi Barang',
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(
                        label: 'Barcode / SKU',
                        value: item.barcode,
                        monospace: true,
                      ),
                      _InfoRow(label: 'Kategori', value: item.category),
                      _InfoRow(
                        label: 'Tipe',
                        value: _dashIfEmpty(item.modelType),
                      ),
                      _InfoRow(
                        label: 'Merek',
                        value: _dashIfEmpty(item.brand),
                      ),
                      _InfoRow(label: 'Kondisi', value: item.condition),
                      _InfoRow(
                        label: 'Tanggal Masuk',
                        value: AppFormatters.date(item.entryDate),
                      ),
                      _InfoRow(
                        label: 'Expired / Garansi',
                        value: item.expiryDate != null
                            ? AppFormatters.date(item.expiryDate!)
                            : '-',
                      ),
                      _InfoRow(
                        label: 'Supplier',
                        value: _dashIfEmpty(item.supplier),
                      ),
                      _InfoRow(
                        label: 'Lokasi Rak',
                        value: _dashIfEmpty(item.rackLocation),
                      ),
                      if (item.notes.isNotEmpty)
                        _InfoRow(label: 'Catatan', value: item.notes),
                    ],
                  ),
                ),
              ),

              // Nomor Seri per unit (jika ada data SN)
              serialsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (serials) {
                  if (!category.requiresSerialNumber && serials.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  final available = serials
                      .where((s) => s.status == SerialStatus.tersedia.code)
                      .length;
                  return Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: cs.primaryContainer,
                          child: Icon(
                            Icons.confirmation_number_outlined,
                            color: cs.primary,
                          ),
                        ),
                        title: const Text(
                          'Nomor Seri Unit',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text(
                          '$available tersedia • ${serials.length} total tercatat',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => showSerialNumberSheet(
                          context,
                          itemName: item.name,
                          serialNumbers: serials,
                        ),
                      ),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              // Riwayat Transaksi (permanen)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Riwayat Transaksi',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => StockCorrectionFormPage(item: item),
                        ),
                      );
                      ref.invalidate(dashboardSummaryProvider);
                    },
                    icon: const Icon(Icons.tune_rounded, size: 18),
                    label: const Text('Koreksi'),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              historyAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (err, _) => Text('Gagal memuat riwayat: $err'),
                data: (history) {
                  if (history.isEmpty) {
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          'Belum ada transaksi untuk barang ini.',
                          style: TextStyle(color: cs.onSurfaceVariant),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (final tx in history) ...[
                        TransactionTile(
                          detail: tx,
                          showPurchasePrice: isAdmin,
                          onCorrect: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => StockCorrectionFormPage(
                                  item: item,
                                  referenceTransaction: tx.transaction,
                                ),
                              ),
                            );
                            ref.invalidate(dashboardSummaryProvider);
                          },
                        ),
                        const SizedBox(height: 8),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _dashIfEmpty(String value) => value.trim().isEmpty ? '-' : value.trim();
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.monospace = false,
  });

  final String label;
  final String value;
  final bool monospace;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: TextStyle(
                color: cs.onSurfaceVariant,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 13.5,
                fontFamily: monospace ? 'monospace' : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
