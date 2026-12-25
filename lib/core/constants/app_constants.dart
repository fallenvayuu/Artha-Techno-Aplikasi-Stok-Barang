/// Konstanta domain aplikasi CV Artha Techno.
class AppConstants {
  AppConstants._();

  static const String appName = 'CV Artha Techno';
  static const String appSubtitle = 'Manajemen Stok Barang';
  static const String dbFileName = 'artha_techno_stok.sqlite';

  /// Ambang batas hari peringatan garansi / expired hampir habis.
  static const int expiryWarningDays = 30;

  /// PIN bawaan saat instalasi pertama (wajib diubah di Pengaturan).
  static const String defaultAdminPin = '123456';
  static const String defaultStaffPin = '111111';
}

/// Peran pengguna.
enum UserRole {
  admin('admin', 'Admin'),
  karyawan('karyawan', 'Karyawan');

  const UserRole(this.code, this.label);
  final String code;
  final String label;

  static UserRole fromCode(String code) {
    return UserRole.values.firstWhere(
      (e) => e.code == code,
      orElse: () => UserRole.karyawan,
    );
  }
}

/// Kategori barang di CV Artha Techno.
enum ItemCategory {
  aksesori('Aksesori', 'Aksesori', false),
  sparepart('Sparepart', 'Sparepart', false);

  const ItemCategory(this.code, this.label, this.requiresSerialNumber);
  final String code;
  final String label;
  final bool requiresSerialNumber;

  static ItemCategory fromCode(String code) {
    return ItemCategory.values.firstWhere(
      (e) => e.code.toLowerCase() == code.toLowerCase(),
      orElse: () => ItemCategory.aksesori,
    );
  }
}

/// Tipe perangkat untuk barang (Laptop, Komputer, Printer).
enum DeviceType {
  laptop('Laptop', 'Laptop'),
  komputer('Komputer', 'Komputer'),
  printer('Printer', 'Printer');

  const DeviceType(this.code, this.label);
  final String code;
  final String label;

  static DeviceType fromCode(String code) {
    final normalized = code.trim().toLowerCase();
    if (normalized == 'pc' || normalized == 'komputer') {
      return DeviceType.komputer;
    }
    if (normalized == 'printer') {
      return DeviceType.printer;
    }
    return DeviceType.laptop;
  }
}

/// Kondisi barang.
enum ItemCondition {
  baru('Baru', 'Baru'),
  bekas('Bekas', 'Bekas'),
  refurbished('Refurbished', 'Refurbished'),
  rusak('Rusak', 'Rusak');

  const ItemCondition(this.code, this.label);
  final String code;
  final String label;

  static ItemCondition fromCode(String code) {
    return ItemCondition.values.firstWhere(
      (e) => e.code.toLowerCase() == code.toLowerCase(),
      orElse: () => ItemCondition.baru,
    );
  }
}

/// Jenis transaksi stok (riwayat bersifat permanen / tidak dapat dihapus).
enum TransactionType {
  masuk('masuk', 'Barang Masuk'),
  keluar('keluar', 'Barang Keluar'),
  koreksiMasuk('koreksi_masuk', 'Koreksi Masuk'),
  koreksiKeluar('koreksi_keluar', 'Koreksi Keluar');

  const TransactionType(this.code, this.label);
  final String code;
  final String label;

  bool get isIncoming =>
      this == TransactionType.masuk || this == TransactionType.koreksiMasuk;
  bool get isCorrection =>
      this == TransactionType.koreksiMasuk ||
      this == TransactionType.koreksiKeluar;

  static TransactionType fromCode(String code) {
    return TransactionType.values.firstWhere(
      (e) => e.code == code,
      orElse: () => TransactionType.masuk,
    );
  }
}

/// Alasan barang keluar.
enum OutReason {
  terjual('terjual', 'Terjual'),
  retur('retur', 'Retur'),
  rusak('rusak', 'Rusak'),
  dipakaiToko('dipakai_toko', 'Dipakai Toko');

  const OutReason(this.code, this.label);
  final String code;
  final String label;

  static OutReason fromCode(String? code) {
    if (code == null) return OutReason.terjual;
    return OutReason.values.firstWhere(
      (e) => e.code == code,
      orElse: () => OutReason.terjual,
    );
  }
}

/// Status nomor seri per unit.
enum SerialStatus {
  tersedia('tersedia', 'Tersedia'),
  terjual('terjual', 'Terjual'),
  retur('retur', 'Retur'),
  rusak('rusak', 'Rusak'),
  dipakaiToko('dipakai_toko', 'Dipakai Toko'),
  koreksiKeluar('koreksi_keluar', 'Koreksi Keluar');

  const SerialStatus(this.code, this.label);
  final String code;
  final String label;

  bool get isAvailable => this == SerialStatus.tersedia;

  static SerialStatus fromCode(String code) {
    return SerialStatus.values.firstWhere(
      (e) => e.code == code,
      orElse: () => SerialStatus.tersedia,
    );
  }

  static SerialStatus fromOutReason(OutReason reason) {
    switch (reason) {
      case OutReason.terjual:
        return SerialStatus.terjual;
      case OutReason.retur:
        return SerialStatus.retur;
      case OutReason.rusak:
        return SerialStatus.rusak;
      case OutReason.dipakaiToko:
        return SerialStatus.dipakaiToko;
    }
  }
}
