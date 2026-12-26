import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/utils/formatters.dart';
import '../providers/reports_provider.dart';

/// Layanan ekspor laporan servis ke file Excel (.xlsx).
class ExcelExportService {
  ExcelExportService._();

  static Future<File> exportAndShare(
    ServiceReportSummary summary, {
    required bool includeInternalCost,
  }) async {
    final excel = Excel.createExcel();
    const sheetName = 'Laporan Servis';
    excel.rename(excel.getDefaultSheet() ?? 'Sheet1', sheetName);
    final sheet = excel[sheetName];

    sheet.appendRow([TextCellValue('${AppConstants.appName} - Laporan Servis')]);
    sheet.appendRow([
      TextCellValue(
        'Periode: ${AppFormatters.date(summary.range.start)} s/d ${AppFormatters.date(summary.range.end)}',
      ),
    ]);
    sheet.appendRow([TextCellValue('')]);
    sheet.appendRow([
      TextCellValue('Kode Servis'),
      TextCellValue('Tgl Diterima'),
      TextCellValue('Customer'),
      TextCellValue('No HP'),
      TextCellValue('Perangkat'),
      TextCellValue('Merek/Tipe'),
      TextCellValue('Keluhan'),
      TextCellValue('Status'),
      TextCellValue('Alasan Cancel'),
      TextCellValue('Estimasi (Rp)'),
      TextCellValue('Biaya Akhir (Rp)'),
      if (includeInternalCost) TextCellValue('Modal (Rp)'),
    ]);

    for (final o in summary.orders) {
      final status = ServiceStatus.fromCode(o.status);
      sheet.appendRow([
        TextCellValue(o.serviceCode),
        TextCellValue(AppFormatters.dateTime(o.receivedAt)),
        TextCellValue(o.customerName),
        TextCellValue(o.customerPhone),
        TextCellValue(o.deviceType),
        TextCellValue(o.brandModel),
        TextCellValue(o.complaint),
        TextCellValue(status.label),
        TextCellValue(o.cancelReason),
        IntCellValue(o.estimatedCost),
        IntCellValue(o.finalCost),
        if (includeInternalCost) IntCellValue(o.internalCost),
      ]);
    }

    sheet.appendRow([TextCellValue('')]);
    sheet.appendRow([
      TextCellValue('Total Servis'),
      IntCellValue(summary.totalCount),
      TextCellValue('Total Pendapatan'),
      IntCellValue(summary.totalRevenue),
      if (includeInternalCost) ...[
        TextCellValue('Total Modal'),
        IntCellValue(summary.totalInternalCost),
        TextCellValue('Estimasi Laba'),
        IntCellValue(summary.estimatedProfit),
      ],
    ]);

    final bytes = excel.encode();
    if (bytes == null) {
      throw StateError('Gagal membuat file Excel.');
    }

    final dir = await getTemporaryDirectory();
    final file = File(
      p.join(dir.path, 'Laporan_Servis_ArthaTechno_${AppFormatters.fileStamp()}.xlsx'),
    );
    await file.writeAsBytes(bytes, flush: true);

    await Share.shareXFiles(
      [XFile(file.path)],
      text: 'Laporan Proses Servis ${AppConstants.appName}',
    );
    return file;
  }
}
