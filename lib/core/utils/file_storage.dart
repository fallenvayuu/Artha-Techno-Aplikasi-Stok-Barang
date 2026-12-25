import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Utilitas penyimpanan lokal untuk foto barang.
class FileStorage {
  FileStorage._();

  static Future<String> saveItemPhoto(String sourcePath, String barcode) async {
    final appDir = await getApplicationDocumentsDirectory();
    final photosDir = Directory(p.join(appDir.path, 'item_photos'));
    if (!await photosDir.exists()) {
      await photosDir.create(recursive: true);
    }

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
}
