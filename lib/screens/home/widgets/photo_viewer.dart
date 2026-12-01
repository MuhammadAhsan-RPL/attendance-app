import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';

/// Layar tampilan foto layar penuh dengan dukungan zoom (InteractiveViewer).
class PhotoViewer extends StatelessWidget {
  final String? photoPath;
  final String title;

  const PhotoViewer({
    super.key,
    required this.photoPath,
    this.title = 'Foto Presensi',
  });

  /// Helper untuk membuka PhotoViewer secara praktis.
  static void show(BuildContext context, {required String? photoPath, String title = 'Foto Presensi'}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PhotoViewer(photoPath: photoPath, title: title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(title, style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          panEnabled: true,
          minScale: 0.5,
          maxScale: 4.0,
          child: _buildPhotoContent(),
        ),
      ),
    );
  }

  Widget _buildPhotoContent() {
    final path = photoPath;

    // Bila path null atau kosong, tampilkan placeholder
    if (path == null || path.trim().isEmpty) {
      return _buildPlaceholder();
    }

    // Cabang 0: [Future Cloud Storage]
    // if (path.startsWith('gs://') || path.startsWith('https://')) { ... }

    // Cabang 1: File lokal
    try {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
        );
      }
    } catch (_) {
      // Abaikan dan lanjutkan ke evaluasi berikutnya
    }

    // Cabang 2: Base64 (dipertahankan untuk kompatibilitas modul)
    try {
      String cleanBase64 = path;
      if (path.contains(',')) {
        cleanBase64 = path.split(',').last;
      }
      final decodedBytes = base64Decode(cleanBase64);
      return Image.memory(
        decodedBytes,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
      );
    } catch (_) {
      // Bukan base64 valid
    }

    // Cabang 3: Placeholder jika file tidak ditemukan atau corrupt
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(
          Icons.image_not_supported_outlined,
          color: Colors.white70,
          size: 72,
        ),
        SizedBox(height: 16),
        Text(
          'Foto tidak tersedia',
          style: TextStyle(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
      ],
    );
  }
}
