import 'dart:async';
import 'package:attendance_app/models/attendance_record.dart';
import 'package:attendance_app/screens/history/history_screen.dart';
import 'package:attendance_app/screens/home/widgets/action_button.dart';
import 'package:attendance_app/screens/home/widgets/attendance_card.dart';
import 'package:attendance_app/screens/home/widgets/camera_button.dart';
import 'package:attendance_app/screens/home/widgets/logout_dialog.dart';
import 'package:attendance_app/screens/home/widgets/profile_card.dart';
import 'package:attendance_app/services/attendance_service.dart';
import 'package:attendance_app/services/auth_services.dart';
import 'package:attendance_app/services/permission_service.dart';
import 'package:attendance_app/services/storage_services.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  final AuthServices? authServices;
  final AttendanceService? attendanceService;
  final PhotoStorage? photoStorage;
  final PermissionService? permissionService;

  const HomeScreen({
    super.key,
    this.authServices,
    this.attendanceService,
    this.photoStorage,
    this.permissionService,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  late final AuthServices _authServices;
  late final AttendanceService _attendanceService;
  late final PhotoStorage _photoStorage;
  late final PermissionService _permissionService;

  StreamSubscription<AttendanceRecord?>? _todaySub;
  AttendanceRecord? _todayRecord;
  String? _streamErrorMessage;
  bool _isStreamLoading = true;
  bool _isLoading = false;

  Timer? _clockTimer;
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _authServices = widget.authServices ?? AuthServices();
    _attendanceService = widget.attendanceService ?? AttendanceService();
    _photoStorage = widget.photoStorage ?? StorageServices();
    _permissionService = widget.permissionService ?? PermissionService();

    _subscribeTodayRecord();

    // Jam realtime untuk pengalaman pengguna yang interaktif
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _currentTime = DateTime.now();
        });
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _todaySub?.cancel();
    _clockTimer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Dilanggan ulang saat aplikasi kembali aktif agar pergantian tanggal terbaca
      _subscribeTodayRecord();
    }
  }

  void _subscribeTodayRecord() {
    final user = _authServices.currentUser;
    if (user == null) {
      return;
    }

    _todaySub?.cancel();
    setState(() {
      _streamErrorMessage = null;
      _isStreamLoading = true;
    });

    _todaySub = _attendanceService.getTodayRecordStream(user.uid).listen(
      (record) {
        if (mounted) {
          setState(() {
            _todayRecord = record;
            _streamErrorMessage = null;
            _isStreamLoading = false;
          });
        }
      },
      onError: (err) {
        if (mounted) {
          setState(() {
            _streamErrorMessage =
                'Gagal memuat status presensi: $err. Ketuk untuk mencoba lagi.';
            _isStreamLoading = false;
          });
        }
      },
    );
  }

  Future<void> _checkIn() async {
    if (_isLoading) return;

    final user = _authServices.currentUser;
    if (user == null) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Ambil foto dulu
      final photoPath = await CameraButton.capturePhoto(
        context,
        photoType: 'checkin',
        storage: _photoStorage,
        permissionService: _permissionService,
      );

      // Pengguna membatalkan pengambilan foto: hentikan tanpa pesan galat
      if (photoPath == null) {
        return;
      }

      final now = DateTime.now();
      final todayDate = DateTime(now.year, now.month, now.day);

      final record = AttendanceRecord(
        id: '', // Diisi oleh createAttendanceRecord
        userId: user.uid,
        checkInTime: now,
        date: todayDate,
        checkInPhotoPath: photoPath,
      );

      await _attendanceService.createAttendanceRecord(record);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 10),
                Text('Presensi masuk berhasil dicatat.'),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mencatat presensi masuk: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _checkOut() async {
    if (_isLoading) return;

    final user = _authServices.currentUser;
    if (user == null) {
      return;
    }

    final currentRecord = _todayRecord;
    if (currentRecord == null) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // Ambil foto dulu
      final photoPath = await CameraButton.capturePhoto(
        context,
        photoType: 'checkout',
        storage: _photoStorage,
        permissionService: _permissionService,
      );

      // Pengguna membatalkan pengambilan foto: hentikan tanpa pesan galat
      if (photoPath == null) {
        return;
      }

      final now = DateTime.now();
      // Pertahankan ID yang sama, update checkOutTime dan checkOutPhotoPath
      final updatedRecord = currentRecord.copyWith(
        checkOutTime: now,
        checkOutPhotoPath: photoPath,
      );

      await _attendanceService.updateAttendanceRecord(updatedRecord);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 10),
                Text('Presensi pulang berhasil dicatat.'),
              ],
            ),
            backgroundColor: Colors.green.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal mencatat presensi pulang: $e'),
            backgroundColor: Colors.red.shade700,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _handleLogout() {
    showLogoutConfirmationDialog(
      context,
      onConfirm: () async {
        await _authServices.signOut();
      },
    );
  }

  void _navigateToHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => HistoryScreen(
          authServices: _authServices,
          attendanceService: _attendanceService,
        ),
      ),
    );
  }

  String _getGreeting() {
    final hour = _currentTime.hour;
    if (hour < 11) return 'Selamat Pagi 🌅';
    if (hour < 15) return 'Selamat Siang ☀️';
    if (hour < 18) return 'Selamat Sore 🌤️';
    return 'Selamat Malam 🌙';
  }

  @override
  Widget build(BuildContext context) {
    final user = _authServices.currentUser;
    final email = user?.email ?? '-';
    final liveClockFormat = DateFormat('HH:mm:ss');

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFF6D00),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.fingerprint_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Presensi Digital'),
          ],
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Icon(
                Icons.history_rounded,
                size: 19,
                color: Color(0xFF334155),
              ),
            ),
            tooltip: 'Riwayat',
            onPressed: _navigateToHistory,
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Icon(
                Icons.logout_rounded,
                size: 19,
                color: Color(0xFFE11D48),
              ),
            ),
            tooltip: 'Keluar',
            onPressed: _handleLogout,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: _isStreamLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: Color(0xFFFF6D00),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Profile Info
                    ProfileCard(email: email),
                    const SizedBox(height: 16),

                    // Live Real-Time Clock & Greeting Banner
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 14,
                      ),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFFFF7ED),
                            const Color(0xFFFFEDD5).withValues(alpha: 0.6),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFFD8A8)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getGreeting(),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF9A3412),
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Waktu Sekarang (Real-time)',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFFC2410C),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFFF6D00).withValues(alpha: 0.1),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.access_time_filled,
                                  size: 16,
                                  color: Color(0xFFFF6D00),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  liveClockFormat.format(_currentTime),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1E293B),
                                    fontFeatures: [],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Error Banner if Stream Failed
                    if (_streamErrorMessage != null) ...[
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.red.shade200),
                        ),
                        child: InkWell(
                          onTap: _subscribeTodayRecord,
                          borderRadius: BorderRadius.circular(14),
                          child: Padding(
                            padding: const EdgeInsets.all(14.0),
                            child: Row(
                              children: [
                                Icon(Icons.error_outline_rounded,
                                    color: Colors.red.shade700),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    _streamErrorMessage!,
                                    style: TextStyle(
                                      color: Colors.red.shade900,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                    ],

                    // Attendance Status Card
                    AttendanceCard(record: _todayRecord),
                    const SizedBox(height: 20),

                    // Action Button Section
                    _buildActionButtonSection(),
                    const SizedBox(height: 14),

                    // Riwayat Navigation Button
                    OutlinedButton.icon(
                      onPressed: _navigateToHistory,
                      icon: const Icon(
                        Icons.history_rounded,
                        color: Color(0xFFFF6D00),
                        size: 20,
                      ),
                      label: const Text(
                        'Lihat Riwayat Presensi Lengkap',
                        style: TextStyle(
                          color: Color(0xFF1E293B),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildActionButtonSection() {
    final record = _todayRecord;

    if (record == null) {
      // Belum masuk -> Tombol Masuk
      return ActionButton(
        type: ActionType.checkIn,
        onPressed: _checkIn,
        isLoading: _isLoading,
      );
    } else if (record.checkOutTime == null) {
      // Sudah masuk -> Tombol Pulang
      return ActionButton(
        type: ActionType.checkOut,
        onPressed: _checkOut,
        isLoading: _isLoading,
      );
    } else {
      // Sudah pulang -> Tidak ada tombol
      return const SizedBox.shrink();
    }
  }
}
