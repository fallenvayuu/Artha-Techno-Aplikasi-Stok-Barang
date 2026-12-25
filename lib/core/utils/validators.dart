import 'formatters.dart';

/// Kumpulan validator form berbahasa Indonesia.
class AppValidators {
  AppValidators._();

  static String? requiredText(String? value, {String label = 'Kolom ini'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  static String? nonNegativeInt(String? value, {String label = 'Nilai'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    final parsed = int.tryParse(value.replaceAll(RegExp(r'[^0-9-]'), ''));
    if (parsed == null) {
      return '$label harus berupa angka';
    }
    if (parsed < 0) {
      return '$label tidak boleh minus';
    }
    return null;
  }

  static String? positiveInt(String? value, {String label = 'Jumlah'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    final parsed = int.tryParse(value.replaceAll(RegExp(r'[^0-9-]'), ''));
    if (parsed == null || parsed <= 0) {
      return '$label harus lebih dari 0';
    }
    return null;
  }

  static String? rupiah(String? value, {String label = 'Harga'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    final parsed = AppFormatters.parseInt(value);
    if (parsed < 0) {
      return '$label tidak boleh negatif';
    }
    return null;
  }

  static String? pin(String? value, {bool optional = false}) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return optional ? null : 'PIN wajib diisi';
    }
    if (!RegExp(r'^\d{4,6}$').hasMatch(trimmed)) {
      return 'PIN harus 4 sampai 6 digit angka';
    }
    return null;
  }
}
