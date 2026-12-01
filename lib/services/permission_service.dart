import 'package:permission_handler/permission_handler.dart';

/// Layanan untuk mengelola izin perangkat, khususnya kamera.
class PermissionService {
  /// Meminta izin akses kamera ke sistem operasi.
  Future<PermissionStatus> requestCameraPermission() async {
    return await Permission.camera.request();
  }

  /// Memeriksa status izin kamera saat ini.
  Future<PermissionStatus> getCameraStatus() async {
    return await Permission.camera.status;
  }

  /// Membuka halaman pengaturan aplikasi di perangkat.
  Future<bool> openSettings() async {
    return await openAppSettings();
  }
}
