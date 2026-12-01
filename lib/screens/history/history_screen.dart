import 'package:attendance_app/models/attendance_record.dart';
import 'package:attendance_app/screens/history/widgets/record_card.dart';
import 'package:attendance_app/services/attendance_service.dart';
import 'package:attendance_app/services/auth_services.dart';
import 'package:flutter/material.dart';

class HistoryScreen extends StatefulWidget {
  final AuthServices? authServices;
  final AttendanceService? attendanceService;

  const HistoryScreen({
    super.key,
    this.authServices,
    this.attendanceService,
  });

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final AuthServices _authServices;
  late final AttendanceService _attendanceService;

  @override
  void initState() {
    super.initState();
    _authServices = widget.authServices ?? AuthServices();
    _attendanceService = widget.attendanceService ?? AttendanceService();
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = _authServices.currentUser;

    if (currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Riwayat Presensi')),
        body: const Center(
          child: Text('Sesi telah berakhir. Silakan masuk kembali.'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Riwayat Presensi'),
      ),
      body: StreamBuilder<List<AttendanceRecord>>(
        stream: _attendanceService.getAttendanceRecords(currentUser.uid),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFFFF6D00),
              ),
            );
          }

          // Error stream ditampilkan sebagai pesan, bukan dianggap daftar kosong
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.error_outline_rounded,
                        size: 44,
                        color: Colors.red.shade700,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Gagal memuat riwayat: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.red.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final records = snapshot.data ?? [];

          // Daftar kosong: pesan netral "Belum ada riwayat presensi"
          if (records.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3E0),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.history_toggle_off_rounded,
                      size: 56,
                      color: Color(0xFFFF6D00),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Belum ada riwayat presensi',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Catatan kehadiran Anda akan otomatis tersimpan di sini.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            );
          }

          // Urutan terbaru dulu berdasarkan checkInTime (urutkan di klien)
          final sortedRecords = List<AttendanceRecord>.from(records)
            ..sort((a, b) => b.checkInTime.compareTo(a.checkInTime));

          return Column(
            children: [
              // Summary Badge
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_outline,
                            size: 14,
                            color: Color(0xFFFF6D00),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${sortedRecords.length} Catatan Presensi Tersimpan',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1E293B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.only(bottom: 16),
                  itemCount: sortedRecords.length,
                  itemBuilder: (context, index) {
                    return RecordCard(record: sortedRecords[index]);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
