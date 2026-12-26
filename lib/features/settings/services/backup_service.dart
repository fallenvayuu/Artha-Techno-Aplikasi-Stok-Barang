import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/formatters.dart';

/// Layanan Backup dan Restore database SQLite lokal.
class BackupService {
  BackupService._();

  static final List<int> _sqliteHeader = utf8.encode('SQLite format 3\u0000');

  /// Membuat salinan file SQLite setelah menyamakan WAL, lalu membuka share sheet.
  static Future<File> createAndShareBackup(AppDatabase db) async {
    await db.flushForBackup();
    final dbFile = await getDatabaseFile();
    if (!await dbFile.exists()) {
      throw StateError('File database tidak ditemukan.');
    }

    final tempDir = await getTemporaryDirectory();
    final backupName =
        'Backup_ArthaTechno_${AppFormatters.fileStamp()}.sqlite';
    final backupFile = File(p.join(tempDir.path, backupName));
    await dbFile.copy(backupFile.path);

    await Share.shareXFiles(
      [XFile(backupFile.path)],
      text: 'Backup Database Servis CV Artha Techno',
    );
    return backupFile;
  }

  /// Memilih file backup `.sqlite` / `.db`, memvalidasi header SQLite,
  /// lalu mengganti file database lokal (pemanggil wajib menutup DB dulu & invalidate provider).
  static Future<String?> pickAndValidateBackupFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );
    if (result == null || result.files.isEmpty) return null;

    final path = result.files.single.path;
    if (path == null) {
      throw StateError('Gagal membaca lokasi file yang dipilih.');
    }

    final file = File(path);
    if (!await file.exists()) {
      throw StateError('File backup tidak ditemukan.');
    }

    final length = await file.length();
    if (length < 100) {
      throw StateError('File yang dipilih terlalu kecil / bukan database SQLite valid.');
    }

    final header = await file.openRead(0, 16).first;
    bool valid = header.length >= 16;
    if (valid) {
      for (int i = 0; i < 16; i++) {
        if (header[i] != _sqliteHeader[i]) {
          valid = false;
          break;
        }
      }
    }
    if (!valid) {
      throw StateError(
        'File bukan database SQLite yang valid (pastikan file berekstensi .sqlite atau .db hasil backup).',
      );
    }

    return path;
  }

  /// Menimpa file database aktif setelah koneksi ditutup.
  static Future<void> replaceDatabaseFile(String sourcePath) async {
    final targetFile = await getDatabaseFile();

    // Hapus file sidecar WAL/SHM lama agar tidak bentrok dengan DB hasil restore.
    for (final suffix in ['-wal', '-shm']) {
      final sidecar = File('${targetFile.path}$suffix');
      if (await sidecar.exists()) {
        await sidecar.delete();
      }
    }

    await File(sourcePath).copy(targetFile.path);
  }
}
