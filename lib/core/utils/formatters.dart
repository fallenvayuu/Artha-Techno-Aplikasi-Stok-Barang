import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Utilitas format Rupiah, tanggal Bahasa Indonesia, nomor WA, dan parsing angka.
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
  static final DateFormat _timeOnly = DateFormat('HH:mm', 'id_ID');
  static final DateFormat _fileStamp = DateFormat('yyyyMMdd_HHmmss');

  static String rupiah(num value) => _rupiah.format(value);
  static String number(num value) => _number.format(value);
  static String date(DateTime value) => _dateShort.format(value);
  static String dateNumeric(DateTime value) => _dateNumeric.format(value);
  static String dateTime(DateTime value) => _dateTime.format(value);
  static String timeOnly(DateTime value) => _timeOnly.format(value);
  static String fileStamp([DateTime? value]) =>
      _fileStamp.format(value ?? DateTime.now());

  /// Mengubah string Rupiah/angka berformat menjadi integer aman.
  static int parseInt(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return 0;
    return int.tryParse(digits) ?? 0;
  }

  /// Normalisasi nomor telepon Indonesia menjadi format internasional `628...` untuk WhatsApp.
  static String normalizeWhatsAppNumber(String raw) {
    final digits = raw.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    if (digits.startsWith('62')) return digits;
    if (digits.startsWith('0')) return '62${digits.substring(1)}';
    if (digits.startsWith('8')) return '62$digits';
    return digits;
  }

  /// Membuat kode servis pendek unik dan mudah dibaca customer.
  static String generateServiceCode(DateTime now, String uuidSeed) {
    final datePart = DateFormat('yyMMdd').format(now);
    final suffix = uuidSeed.replaceAll('-', '').toUpperCase().substring(0, 4);
    return 'SRV-$datePart-$suffix';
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
