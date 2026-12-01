import 'dart:io';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Kontrak antarmuka penyimpanan foto presensi.
abstract class PhotoStorage {
  /// Menyimpan foto dari [sourcePath] dengan tipe [photoType] ('checkin' atau 'checkout').
  /// Mengembalikan path lokal yang tersimpan.
  Future<String> savePhoto(String sourcePath, String photoType);
}

/// Implementasi lokal dari PhotoStorage.
class StorageServices implements PhotoStorage {
  @override
  Future<String> savePhoto(String sourcePath, String photoType) async {
    if (photoType != 'checkin' && photoType != 'checkout') {
      throw ArgumentError(
        "photoType hanya 'checkin' atau 'checkout', diterima: $photoType",
      );
    }

    final sourceFile = File(sourcePath);
    if (!await sourceFile.exists()) {
      throw FileSystemException('File foto sumber tidak ditemukan', sourcePath);
    }

    final appDir = await getApplicationDocumentsDirectory();
    final targetDir = Directory(p.join(appDir.path, 'attendance_photos'));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final now = DateTime.now();
    final timestamp = '${now.year.toString().padLeft(4, '0')}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';

    final fileName = '${timestamp}_$photoType.jpg';
    final targetPath = p.join(targetDir.path, fileName);

    final compressedXFile = await FlutterImageCompress.compressAndGetFile(
      sourcePath,
      targetPath,
      quality: 75,
      format: CompressFormat.jpeg,
    );

    if (compressedXFile == null) {
      throw Exception('Gagal mengompresi atau menyimpan foto presensi.');
    }

    return compressedXFile.path;
  }

  /// Meski bernama upload, versi ini hanya menyimpan lokal.
  Future<String> uploadAttendancePhoto(
    String sourcePath,
    String photoType,
  ) async {
    return await savePhoto(sourcePath, photoType);
  }
}
