import 'package:attendance_app/services/permission_service.dart';
import 'package:attendance_app/services/storage_services.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final bool isLoading;

  const CameraButton({
    super.key,
    required this.label,
    this.icon = Icons.camera_alt,
    required this.onPressed,
    this.isLoading = false,
  });

  /// Menjalankan alur pengambilan foto presensi sesuai spesifikasi PRD.
  /// Mengembalikan path foto jika berhasil, atau null jika dibatalkan/ditolak.
  static Future<String?> capturePhoto(
    BuildContext context, {
    required String photoType,
    required PhotoStorage storage,
    PermissionService? permissionService,
    ImagePicker? imagePicker,
  }) async {
    final permissions = permissionService ?? PermissionService();
    final picker = imagePicker ?? ImagePicker();

    // 1. Minta izin kamera lewat PermissionService
    final status = await permissions.requestCameraPermission();

    if (status.isPermanentlyDenied || status.isRestricted) {
      // 6. Izin ditolak permanen: dialog dengan tombol yang memanggil openAppSettings()
      if (context.mounted) {
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Izin Kamera Diperlukan'),
            content: const Text(
              'Izin kamera telah dinonaktifkan secara permanen. '
              'Silakan buka pengaturan aplikasi untuk memberikan izin agar dapat mengambil foto presensi.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.of(dialogContext).pop();
                  permissions.openSettings();
                },
                child: const Text('Buka Pengaturan'),
              ),
            ],
          ),
        );
      }
      return null;
    }

    if (!status.isGranted && !status.isLimited) {
      // 5. Izin ditolak biasa: dialog yang menjelaskan mengapa kamera dibutuhkan, dengan tombol coba lagi
      if (context.mounted) {
        final bool? retry = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('Izin Kamera Dibutuhkan'),
            content: const Text(
              'Aplikasi membutuhkan akses kamera untuk mengambil foto bukti presensi Anda.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Batal'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        );

        if (retry == true && context.mounted) {
          return await capturePhoto(
            context,
            photoType: photoType,
            storage: storage,
            permissionService: permissions,
            imagePicker: picker,
          );
        }
      }
      return null;
    }

    // 2. Izin diberikan: buka kamera dengan image_picker (ImageSource.camera)
    final XFile? capturedFile = await picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
    );

    // 3. Pengguna membatalkan pengambilan foto: hentikan, tidak ada record
    if (capturedFile == null) {
      return null;
    }

    // 4. Foto didapat: kompres lalu simpan lewat PhotoStorage
    // 7. Kompresi/penyimpanan gagal: lemparkan error, jangan diam-diam memakai path asli
    final savedPath = await storage.savePhoto(capturedFile.path, photoType);
    return savedPath;
  }

  @override
  Widget build(BuildContext context) {
    return FilledButton.icon(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: isLoading
          ? const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
          : Icon(icon),
      label: Text(
        label,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
