import 'package:attendance_app/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserProfile Model Tests', () {
    test('Serialisasi dan deserialisasi UserProfile', () {
      final now = DateTime(2026, 11, 16, 10, 30, 0);
      final profile = UserProfile(
        id: 'usr_123',
        email: 'user@example.com',
        fullName: 'Budi Santoso',
        createdAt: now,
        role: 'Pengguna',
      );

      final json = profile.toJson();
      expect(json['id'], 'usr_123');
      expect(json['email'], 'user@example.com');
      expect(json['full_name'], 'Budi Santoso');
      expect(json['created_at'], now.toIso8601String());
      expect(json['role'], 'Pengguna');

      final fromJson = UserProfile.fromJson(json);
      expect(fromJson.id, profile.id);
      expect(fromJson.email, profile.email);
      expect(fromJson.fullName, profile.fullName);
      expect(fromJson.createdAt, profile.createdAt);
      expect(fromJson.role, profile.role);
    });

    test('Default role adalah Pengguna', () {
      final profile = UserProfile(
        id: 'usr_1',
        email: 'test@example.com',
        fullName: 'User Test',
        createdAt: DateTime.now(),
      );

      expect(profile.role, 'Pengguna');
    });
  });
}
