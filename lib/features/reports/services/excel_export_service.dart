import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/daos/report_dao.dart';
import '../../../core/utils/formatters.dart';

/// Layanan ekspor laporan stok ke file Excel (.xlsx).
class ExcelExportService {
  ExcelExportService._();

  static Future<File> generateReportExcel({
    required ReportSummary summary,
    required DateTime startDate,
    required DateTime endDate,
    required bool includePurchasePrice,
  }) async {
    final excel = Excel.createExcel();
    final sheetName = 'Laporan Stok';
    final defaultSheet = excel.getDefaultSheet();
    if (defaultSheet != null && defaultSheet != sheetName) {
      excel.rename(defaultSheet, sheetName);
    }
    final sheet = excel[sheetName];

    // Header judul
    sheet.appendRow([TextCellValue('${AppConstants.appName} - Laporan Stok')]);
    sheet.appendRow([
      TextCellValue(
        'Periode: ${AppFormatters.date(startDate)} s/d ${AppFormatters.date(endDate)}',
      ),
    ]);
    sheet.appendRow([
      TextCellValue(
        'Dicetak: ${AppFormatters.dateTime(DateTime.now())}',
      ),
    ]);
    sheet.appendRow([]);

    // Ringkasan angka
    sheet.appendRow([
      TextCellValue('Ringkasan'),
      TextCellValue('Total Masuk (unit)'),
      IntCellValue(summary.totalInUnits),
      TextCellValue('Total Keluar (unit)'),
      IntCellValue(summary.totalOutUnits),
    ]);
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Koreksi Masuk (unit)'),
      IntCellValue(summary.totalCorrectionInUnits),
      TextCellValue('Koreksi Keluar (unit)'),
      IntCellValue(summary.totalCorrectionOutUnits),
    ]);
    sheet.appendRow([
      TextCellValue(''),
      TextCellValue('Total Penjualan (Rp)'),
      IntCellValue(summary.totalSaleValue),
      if (includePurchasePrice) TextCellValue('Total Pembelian (Rp)'),
      if (includePurchasePrice) IntCellValue(summary.totalPurchaseValue),
    ]);
    sheet.appendRow([]);

    // Header tabel transaksi
    sheet.appendRow([
      TextCellValue('Tanggal'),
      TextCellValue('ID'),
      TextCellValue('Jenis'),
      TextCellValue('Alasan'),
      TextCellValue('Barcode'),
      TextCellValue('Nama Barang'),
      TextCellValue('Kategori'),
      TextCellValue('Jumlah'),
      TextCellValue('Stok Sebelum'),
      TextCellValue('Stok Sesudah'),
      TextCellValue('Pihak (Supplier/Pembeli)'),
      TextCellValue('Harga Satuan (Rp)'),
      TextCellValue('Subtotal (Rp)'),
      TextCellValue('Nomor Seri'),
      TextCellValue('Petugas'),
      TextCellValue('Catatan'),
    ]);

    for (final detail in summary.transactions) {
      final tx = detail.transaction;
      final type = detail.typeEnum;
      final canShowPrice =
          includePurchasePrice || type == TransactionType.keluar;
      final price = canShowPrice ? tx.unitPrice : 0;
      final subtotal = canShowPrice ? tx.unitPrice * tx.quantity : 0;

      sheet.appendRow([
        TextCellValue(AppFormatters.dateNumeric(tx.transactionDate)),
        IntCellValue(tx.id),
        TextCellValue(type.label),
        TextCellValue(
          type == TransactionType.keluar ? detail.outReasonEnum.label : '-',
        ),
        TextCellValue(detail.itemBarcode),
        TextCellValue(detail.itemName),
        TextCellValue(detail.itemCategory),
        IntCellValue(tx.quantity),
        IntCellValue(tx.stockBefore),
        IntCellValue(tx.stockAfter),
        TextCellValue(tx.partyName),
        IntCellValue(price),
        IntCellValue(subtotal),
        TextCellValue(detail.serialNumbers.join(', ')),
        TextCellValue(detail.userName),
        TextCellValue(tx.notes),
      ]);
    }

    final bytes = excel.encode();
    if (bytes == null) {
      throw StateError('Gagal membuat file Excel.');
    }

    final dir = await getTemporaryDirectory();
    final fileName =
        'Laporan_Stok_ArthaTechno_${AppFormatters.fileStamp()}.xlsx';
    final file = File(p.join(dir.path, fileName));
    await file.writeAsBytes(bytes, flush: true);
    return file;
  }
}
