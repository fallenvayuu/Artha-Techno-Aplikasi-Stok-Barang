import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Utilitas format Rupiah, tanggal Bahasa Indonesia, dan parsing angka.
class AppFormatters {
  AppFormatters._();

  static final NumberFormat _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _number = NumberFormat.decimalPattern('id_ID');
  static final DateFormat _dateShort = DateFormat('dd MMM yyyy', 'id_ID');
  static final DateFormat _dateNumeric = DateFormat('dd/MM/yyyy', 'id_ID');
  static final DateFormat _dateTime = DateFormat('dd MMM yyyy, HH:mm', 'id_ID');
  static final DateFormat _fileStamp = DateFormat('yyyyMMdd_HHmmss');

  static String rupiah(num value) => _rupiah.format(value);
  static String number(num value) => _number.format(value);
  static String date(DateTime value) => _dateShort.format(value);
  static String dateNumeric(DateTime value) => _dateNumeric.format(value);
  static String dateTime(DateTime value) => _dateTime.format(value);
  static String fileStamp([DateTime? value]) =>
      _fileStamp.format(value ?? DateTime.now());

  /// Mengubah string Rupiah/angka berformat menjadi integer aman.
  static int parseInt(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  /// Memecah input teks multi-baris/koma/titik koma menjadi daftar nomor seri unik.
  static List<String> parseSerialNumbers(String raw) {
    final parts = raw.split(RegExp(r'[\n,;]+'));
    final seen = <String>{};
    final result = <String>[];
    for (final part in parts) {
      final cleaned = part.trim();
      if (cleaned.isNotEmpty && seen.add(cleaned)) {
        result.add(cleaned);
      }
    }
    return result;
  }
}

/// Formatter input angka ribuan Rupiah agar nyaman diketik di layar sentuh.
class ThousandsSeparatorFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) {
      return const TextEditingValue(text: '');
    }
    final number = int.tryParse(digits);
    if (number == null) return oldValue;
    final formatted = NumberFormat.decimalPattern('id_ID').format(number);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
