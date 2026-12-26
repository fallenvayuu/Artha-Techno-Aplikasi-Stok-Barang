/// Konstanta domain aplikasi proses servis CV Artha Techno.
class AppConstants {
  AppConstants._();

  static const String appName = 'CV Artha Techno';
  static const String appSubtitle = 'Proses Servis & Alarm Jadwal';
  static const String dbFileName = 'artha_techno_stok.sqlite';

  /// Aturan alarm otomatis (sesuai SOP bengkel servis CV Artha Techno).
  static const int checkAlarmDays = 2; // Alarm proses cek (info hasil cek)
  static const int checkFollowupDays = 3; // Batas akhir info ke customer (2-3 hari)
  static const int workDeadlineDays = 7; // Pengerjaan maksimal 1 minggu (7 hari)
  static const int pickupDeadlineDays = 30; // Pengambilan maksimal 1 bulan (30 hari)

  /// PIN bawaan saat instalasi pertama (wajib diubah di Pengaturan).
  static const String defaultAdminPin = '123456';
  static const String defaultStaffPin = '111111';

  /// Pilihan cepat kelengkapan unit yang diterima.
  static const List<String> accessoryPresets = [
    'Charger / Adaptor',
    'Tas',
    'Mouse',
    'Kabel Power',
    'Kabel USB',
    'Cartridge / Tinta',
    'Dus / Box',
  ];

  /// Pilihan cepat alasan pembatalan (Cancel).
  static const List<String> cancelReasonPresets = [
    'Tidak cocok harga',
    'Batal dari customer',
    'Sparepart tidak tersedia',
    'Kerusakan terlalu parah',
    'Unit diambil sebelum selesai',
    'Lainnya',
  ];

  /// Pilihan metode pembayaran saat serah terima unit.
  static const List<String> paymentMethods = [
    'Tunai',
    'Transfer',
    'QRIS',
    'Garansi / Gratis',
  ];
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

/// Jenis perangkat servis.
enum ServiceDeviceType {
  laptop('Laptop', 'Laptop'),
  komputer('Komputer', 'Komputer'),
  printer('Printer', 'Printer'),
  lainnya('Lainnya', 'Lainnya');

  const ServiceDeviceType(this.code, this.label);
  final String code;
  final String label;

  static ServiceDeviceType fromCode(String code) {
    final normalized = code.trim().toLowerCase();
    if (normalized == 'pc' || normalized == 'komputer') {
      return ServiceDeviceType.komputer;
    }
    if (normalized == 'printer') {
      return ServiceDeviceType.printer;
    }
    if (normalized == 'laptop') {
      return ServiceDeviceType.laptop;
    }
    return ServiceDeviceType.lainnya;
  }
}

/// Tahapan status proses servis barang diterima.
enum ServiceStatus {
  diterima('diterima', 'Diterima'),
  prosesCek('proses_cek', 'Proses Cek'),
  pengerjaan('pengerjaan', 'Pengerjaan'),
  selesai('selesai', 'Selesai'),
  sudahDiambil('sudah_diambil', 'Sudah Diambil'),
  dibatalkan('dibatalkan', 'Cancel');

  const ServiceStatus(this.code, this.label);
  final String code;
  final String label;

  bool get isActive =>
      this != ServiceStatus.sudahDiambil && this != ServiceStatus.dibatalkan;

  bool get isCheckingPhase =>
      this == ServiceStatus.diterima || this == ServiceStatus.prosesCek;

  bool get isClosed => !isActive;

  static ServiceStatus fromCode(String code) {
    return ServiceStatus.values.firstWhere(
      (e) => e.code == code,
      orElse: () => ServiceStatus.diterima,
    );
  }
}

/// Jenis alarm servis aktif.
enum ServiceAlarmKind {
  check('check', 'Alarm Cek (2-3 Hari)'),
  work('work', 'Alarm Pengerjaan (7 Hari)'),
  pickup('pickup', 'Alarm Pengambilan (1 Bulan)');

  const ServiceAlarmKind(this.code, this.label);
  final String code;
  final String label;
}
