import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Utilitas penyimpanan lokal & kompresi foto barang untuk sinkronisasi cloud.
class FileStorage {
  FileStorage._();

  /// Maksimal ukuran byte JPEG sebelum diubah ke Base64 (agar aman di bawah batas 1 MB Firestore).
  static const int maxCloudPhotoBytes = 250 * 1024;

  static Future<Directory> _getPhotosDir() async {
    final appDir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(appDir.path, 'item_photos'));
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }
    return photosDir;
  }

  static Future<String> saveItemPhoto(String sourcePath, String barcode) async {
    final photosDir = await _getPhotosDir();
    final safeBarcode = barcode.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final ext = p.extension(sourcePath).isNotEmpty
        ? p.extension(sourcePath)
        : '.jpg';
    final fileName =
        '${safeBarcode}_${DateTime.now().millisecondsSinceEpoch}$ext';
    final targetPath = p.join(photosDir.path, fileName);

    final copied = await File(sourcePath).copy(targetPath);
    return copied.path;
  }

  /// Menyimpan foto dari data bytes (hasil sinkronisasi Base64 Firestore).
  static Future<String> saveItemPhotoBytes(
    Uint8List bytes,
    String barcode, {
    int? versionMs,
  }) async {
    final photosDir = await _getPhotosDir();
    final safeBarcode = barcode.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    final stamp = versionMs ?? DateTime.now().millisecondsSinceEpoch;
    final fileName = '${safeBarcode}_cloud_$stamp.jpg';
    final targetPath = p.join(photosDir.path, fileName);

    final file = File(targetPath);
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  /// Mengompres foto lokal ke JPEG kecil lalu mengembalikan Base64 agar bisa
  /// disinkronkan langsung lewat Cloud Firestore (100% gratis Spark plan).
  static Future<String?> compressPhotoToBase64(String photoPath) async {
    final file = File(photoPath);
    if (!await file.exists()) return null;

    final rawBytes = await file.readAsBytes();
    final encoded = await compute(_compressInIsolate, rawBytes);
    if (encoded == null) return null;
    return base64Encode(encoded);
  }
}

Uint8List? _compressInIsolate(Uint8List rawBytes) {
  final decoded = img.decodeImage(rawBytes);
  if (decoded == null) return null;

  var resized = decoded;
  if (decoded.width > 640 || decoded.height > 640) {
    resized = img.copyResize(
      decoded,
      width: decoded.width >= decoded.height ? 640 : null,
      height: decoded.height > decoded.width ? 640 : null,
    );
  }

  for (final quality in [60, 48, 36, 26]) {
    final jpg = Uint8List.fromList(img.encodeJpg(resized, quality: quality));
    if (jpg.lengthInBytes <= FileStorage.maxCloudPhotoBytes) {
      return jpg;
    }
  }

  final smaller = img.copyResize(resized, width: 420);
  return Uint8List.fromList(img.encodeJpg(smaller, quality: 32));
}
