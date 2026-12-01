import 'package:attendance_app/models/attendance_record.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AttendanceRecord Model Tests', () {
    final sampleDate = DateTime(2026, 11, 16);
    final checkIn = DateTime(2026, 11, 16, 8, 0, 0);
    final checkOut = DateTime(2026, 11, 16, 16, 0, 0);

    test('Round-trip toJson dan fromJson', () {
      final record = AttendanceRecord(
        id: 'rec_123',
        userId: 'user_456',
        checkInTime: checkIn,
        checkOutTime: checkOut,
        date: sampleDate,
        location: 'Jakarta',
        notes: 'Hadir tepat waktu',
        checkInPhotoPath: '/path/to/checkin.jpg',
        checkOutPhotoPath: '/path/to/checkout.jpg',
      );

      final json = record.toJson();
      final fromJson = AttendanceRecord.fromJson(json);

      expect(fromJson.id, record.id);
      expect(fromJson.userId, record.userId);
      expect(fromJson.checkInTime, record.checkInTime);
      expect(fromJson.checkOutTime, record.checkOutTime);
      expect(fromJson.date, record.date);
      expect(fromJson.location, record.location);
      expect(fromJson.notes, record.notes);
      expect(fromJson.checkInPhotoPath, record.checkInPhotoPath);
      expect(fromJson.checkOutPhotoPath, record.checkOutPhotoPath);
    });

    test('Tanggal berformat YYYY-MM-DD pada toJson', () {
      final record = AttendanceRecord(
        id: 'rec_1',
        userId: 'user_1',
        checkInTime: checkIn,
        date: DateTime(2026, 5, 9),
      );

      final json = record.toJson();
      expect(json['date'], '2026-05-09');
    });

    test('copyWith melengkapi checkOutTime dan checkOutPhotoPath', () {
      final initialRecord = AttendanceRecord(
        id: 'rec_1',
        userId: 'user_1',
        checkInTime: checkIn,
        date: sampleDate,
        checkInPhotoPath: '/path/checkin.jpg',
      );

      final updatedRecord = initialRecord.copyWith(
        checkOutTime: checkOut,
        checkOutPhotoPath: '/path/checkout.jpg',
      );

      expect(updatedRecord.id, initialRecord.id);
      expect(updatedRecord.userId, initialRecord.userId);
      expect(updatedRecord.checkInTime, initialRecord.checkInTime);
      expect(updatedRecord.checkInPhotoPath, initialRecord.checkInPhotoPath);
      expect(updatedRecord.checkOutTime, checkOut);
      expect(updatedRecord.checkOutPhotoPath, '/path/checkout.jpg');
    });

    test('totalHours bernilai null sebelum check-out (pulang)', () {
      final record = AttendanceRecord(
        id: 'rec_1',
        userId: 'user_1',
        checkInTime: checkIn,
        date: sampleDate,
      );

      expect(record.totalHours, isNull);
    });

    test('totalHours menghasilkan 8 jam untuk 08:00 sampai 16:00', () {
      final record = AttendanceRecord(
        id: 'rec_1',
        userId: 'user_1',
        checkInTime: DateTime(2026, 11, 16, 8, 0, 0),
        checkOutTime: DateTime(2026, 11, 16, 16, 0, 0),
        date: sampleDate,
      );

      expect(record.totalHours, const Duration(hours: 8));
      expect(record.totalHours?.inHours, 8);
    });

    test('totalHours menghasilkan 8 jam 30 menit untuk 08:15 sampai 16:45', () {
      final record = AttendanceRecord(
        id: 'rec_1',
        userId: 'user_1',
        checkInTime: DateTime(2026, 11, 16, 8, 15, 0),
        checkOutTime: DateTime(2026, 11, 16, 16, 45, 0),
        date: sampleDate,
      );

      expect(record.totalHours, const Duration(hours: 8, minutes: 30));
      expect(record.totalHours?.inHours, 8);
      expect(record.totalHours?.inMinutes.remainder(60), 30);
    });
  });
}
