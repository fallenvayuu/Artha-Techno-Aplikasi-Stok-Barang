import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/constants/app_constants.dart';
import '../../../core/database/daos/report_dao.dart';
import '../../../core/utils/formatters.dart';

/// Layanan ekspor laporan stok ke dokumen PDF siap cetak / dibagikan.
class PdfExportService {
  PdfExportService._();

  static Future<Uint8List> generateReportPdf({
    required ReportSummary summary,
    required DateTime startDate,
    required DateTime endDate,
    required bool includePurchasePrice,
  }) async {
    final doc = pw.Document();

    final rows = summary.transactions.map((detail) {
      final tx = detail.transaction;
      final type = detail.typeEnum;
      final canShowPrice =
          includePurchasePrice || type == TransactionType.keluar;
      final sign = type.isIncoming ? '+' : '-';

      return [
        AppFormatters.dateNumeric(tx.transactionDate),
        type.label,
        '${detail.itemName}\n(${detail.itemBarcode})',
        '$sign${tx.quantity}',
        '${tx.stockBefore} -> ${tx.stockAfter}',
        tx.partyName.isNotEmpty ? tx.partyName : '-',
        canShowPrice && tx.unitPrice > 0
            ? AppFormatters.rupiah(tx.unitPrice * tx.quantity)
            : '-',
        detail.userName,
      ];
    }).toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(24),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              '${AppConstants.appName} - Laporan Stok Barang',
              style: pw.TextStyle(
                fontSize: 16,
                fontWeight: pw.FontWeight.bold,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Text(
              'Periode: ${AppFormatters.date(startDate)} s/d ${AppFormatters.date(endDate)}  |  Dicetak: ${AppFormatters.dateTime(DateTime.now())}',
              style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
            ),
            pw.Divider(thickness: 0.8),
          ],
        ),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Halaman ${context.pageNumber} dari ${context.pagesCount}',
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey600),
          ),
        ),
        build: (context) => [
          // Ringkasan atas
          pw.Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              _summaryBox('Total Masuk', '${summary.totalInUnits} unit'),
              _summaryBox('Total Keluar', '${summary.totalOutUnits} unit'),
              _summaryBox(
                'Koreksi (+/-)',
                '+${summary.totalCorrectionInUnits} / -${summary.totalCorrectionOutUnits}',
              ),
              _summaryBox(
                'Total Penjualan',
                AppFormatters.rupiah(summary.totalSaleValue),
              ),
              if (includePurchasePrice)
                _summaryBox(
                  'Total Pembelian',
                  AppFormatters.rupiah(summary.totalPurchaseValue),
                ),
            ],
          ),
          pw.SizedBox(height: 14),
          if (rows.isEmpty)
            pw.Center(
              child: pw.Padding(
                padding: const pw.EdgeInsets.all(24),
                child: pw.Text(
                  'Tidak ada transaksi pada rentang tanggal yang dipilih.',
                ),
              ),
            )
          else
            pw.TableHelper.fromTextArray(
              headers: const [
                'Tanggal',
                'Jenis',
                'Barang',
                'Qty',
                'Stok',
                'Supplier / Pembeli',
                'Total (Rp)',
                'Petugas',
              ],
              data: rows,
              headerStyle: pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.white,
              ),
              headerDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFF0F4C81),
              ),
              cellStyle: const pw.TextStyle(fontSize: 8),
              cellAlignment: pw.Alignment.centerLeft,
              columnWidths: {
                0: const pw.FixedColumnWidth(58),
                1: const pw.FixedColumnWidth(72),
                2: const pw.FlexColumnWidth(2.4),
                3: const pw.FixedColumnWidth(36),
                4: const pw.FixedColumnWidth(58),
                5: const pw.FlexColumnWidth(1.4),
                6: const pw.FixedColumnWidth(78),
                7: const pw.FixedColumnWidth(64),
              },
              oddRowDecoration: const pw.BoxDecoration(
                color: PdfColor.fromInt(0xFFF3F6FA),
              ),
            ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _summaryBox(String label, String value) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey400, width: 0.6),
        borderRadius: const pw.BorderRadius.all(pw.Radius.circular(4)),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 8, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 2),
          pw.Text(
            value,
            style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
