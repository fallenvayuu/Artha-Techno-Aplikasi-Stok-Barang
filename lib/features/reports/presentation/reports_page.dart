import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/daos/report_dao.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../auth/providers/auth_provider.dart';
import '../../transactions/presentation/widgets/transaction_tile.dart';
import '../providers/reports_provider.dart';
import '../services/excel_export_service.dart';
import '../services/pdf_export_service.dart';

class ReportsPage extends ConsumerStatefulWidget {
  const ReportsPage({super.key});

  @override
  ConsumerState<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends ConsumerState<ReportsPage> {
  bool _exporting = false;

  Future<void> _pickDateRange(ReportFilter current) async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2015),
      lastDate: DateTime(2040),
      initialDateRange: DateTimeRange(
        start: current.startDate,
        end: current.endDate,
      ),
      locale: const Locale('id', 'ID'),
    );
    if (picked == null) return;
    ref.read(reportFilterProvider.notifier).state = current.copyWith(
      startDate: picked.start,
      endDate: picked.end,
    );
  }

  void _setQuickRange(String preset) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final current = ref.read(reportFilterProvider);

    DateTime start = today;
    if (preset == '7d') {
      start = today.subtract(const Duration(days: 6));
    } else if (preset == 'month') {
      start = DateTime(now.year, now.month, 1);
    }

    ref.read(reportFilterProvider.notifier).state = current.copyWith(
      startDate: start,
      endDate: today,
    );
  }

  Future<void> _exportExcel(ReportSummary summary) async {
    final filter = ref.read(reportFilterProvider);
    final isAdmin = ref.read(isAdminProvider);
    setState(() => _exporting = true);
    try {
      final file = await ExcelExportService.generateReportExcel(
        summary: summary,
        startDate: filter.startDate,
        endDate: filter.endDate,
        includePurchasePrice: isAdmin,
      );
      await Share.shareXFiles(
        [XFile(file.path)],
        text:
            'Laporan Stok ${AppConstants.appName} (${AppFormatters.date(filter.startDate)} - ${AppFormatters.date(filter.endDate)})',
      );
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Gagal ekspor Excel: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportPdf(ReportSummary summary) async {
    final filter = ref.read(reportFilterProvider);
    final isAdmin = ref.read(isAdminProvider);
    setState(() => _exporting = true);
    try {
      final bytes = await PdfExportService.generateReportPdf(
        summary: summary,
        startDate: filter.startDate,
        endDate: filter.endDate,
        includePurchasePrice: isAdmin,
      );
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'Laporan_Stok_ArthaTechno_${AppFormatters.fileStamp()}.pdf',
      );
    } catch (e) {
      if (mounted) {
        showAppSnackBar(context, 'Gagal ekspor PDF: $e', isError: true);
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(reportFilterProvider);
    final reportAsync = ref.watch(reportSummaryProvider);
    final isAdmin = ref.watch(isAdminProvider);
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Laporan Stok'),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.invalidate(reportSummaryProvider),
          ),
        ],
      ),
      body: Column(
        children: [
          // Panel rentang tanggal & filter jenis
          Container(
            color: cs.surface,
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => _pickDateRange(filter),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Rentang Tanggal',
                      prefixIcon: Icon(Icons.date_range_rounded),
                      suffixIcon: Icon(Icons.edit_calendar_outlined),
                    ),
                    child: Text(
                      '${AppFormatters.date(filter.startDate)} – ${AppFormatters.date(filter.endDate)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ActionChip(
                        label: const Text('Hari Ini'),
                        onPressed: () => _setQuickRange('today'),
                      ),
                      const SizedBox(width: 6),
                      ActionChip(
                        label: const Text('7 Hari'),
                        onPressed: () => _setQuickRange('7d'),
                      ),
                      const SizedBox(width: 6),
                      ActionChip(
                        label: const Text('Bulan Ini'),
                        onPressed: () => _setQuickRange('month'),
                      ),
                      const SizedBox(width: 10),
                      FilterChip(
                        label: const Text('Semua Jenis'),
                        selected: filter.type == null,
                        onSelected: (_) {
                          ref.read(reportFilterProvider.notifier).state =
                              filter.copyWith(clearType: true);
                        },
                      ),
                      const SizedBox(width: 6),
                      ...TransactionType.values.map(
                        (type) => Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: FilterChip(
                            label: Text(type.label),
                            selected: filter.type == type,
                            onSelected: (selected) {
                              ref.read(reportFilterProvider.notifier).state =
                                  selected
                                      ? filter.copyWith(type: type)
                                      : filter.copyWith(clearType: true);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: reportAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (err, _) =>
                  Center(child: Text('Gagal memuat laporan: $err')),
              data: (summary) {
                return ListView(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                  children: [
                    // Tombol ekspor Excel & PDF
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF1D6F42),
                              foregroundColor: Colors.white,
                            ),
                            onPressed: _exporting
                                ? null
                                : () => _exportExcel(summary),
                            icon: const Icon(Icons.table_chart_outlined),
                            label: const Text('Ekspor Excel'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppTheme.dangerColor,
                              foregroundColor: Colors.white,
                            ),
                            onPressed:
                                _exporting ? null : () => _exportPdf(summary),
                            icon: const Icon(Icons.picture_as_pdf_outlined),
                            label: const Text('Ekspor PDF'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Kartu ringkasan laporan
                    Row(
                      children: [
                        Expanded(
                          child: _MiniSummaryCard(
                            label: 'Masuk',
                            value: '+${summary.totalInUnits} unit',
                            color: AppTheme.successColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MiniSummaryCard(
                            label: 'Keluar',
                            value: '-${summary.totalOutUnits} unit',
                            color: AppTheme.dangerColor,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _MiniSummaryCard(
                            label: 'Koreksi',
                            value:
                                '+${summary.totalCorrectionInUnits}/-${summary.totalCorrectionOutUnits}',
                            color: AppTheme.warningColor,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          children: [
                            _ValueLine(
                              label: 'Total Nilai Penjualan',
                              value:
                                  AppFormatters.rupiah(summary.totalSaleValue),
                              color: cs.primary,
                            ),
                            if (isAdmin) ...[
                              const SizedBox(height: 6),
                              _ValueLine(
                                label: 'Total Nilai Pembelian',
                                value: AppFormatters.rupiah(
                                  summary.totalPurchaseValue,
                                ),
                                color: cs.onSurface,
                              ),
                              const Divider(height: 14),
                              _ValueLine(
                                label: 'Selisih Arus (Jual - Beli)',
                                value: AppFormatters.rupiah(
                                  summary.estimatedMargin,
                                ),
                                color: summary.estimatedMargin >= 0
                                    ? AppTheme.successColor
                                    : AppTheme.dangerColor,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),

                    Text(
                      'Daftar Transaksi (${summary.transactions.length})',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),

                    if (summary.transactions.isEmpty)
                      const EmptyState(
                        icon: Icons.receipt_long_outlined,
                        title: 'Belum ada transaksi',
                        subtitle:
                            'Tidak ada riwayat pada rentang tanggal ini.',
                      )
                    else
                      ...summary.transactions.map(
                        (detail) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: TransactionTile(
                            detail: detail,
                            showPurchasePrice: isAdmin,
                            showItemName: true,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniSummaryCard extends StatelessWidget {
  const _MiniSummaryCard({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
        child: Column(
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueLine extends StatelessWidget {
  const _ValueLine({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 13)),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}
