/// Model data untuk presensi pengguna (immutable).
class AttendanceRecord {
  final String id;
  final String userId;
  final DateTime checkInTime;
  final DateTime? checkOutTime;
  final DateTime date;
  final String? location;
  final String? notes;
  final String? checkInPhotoPath;
  final String? checkOutPhotoPath;

  const AttendanceRecord({
    required this.id,
    required this.userId,
    required this.checkInTime,
    this.checkOutTime,
    required this.date,
    this.location,
    this.notes,
    this.checkInPhotoPath,
    this.checkOutPhotoPath,
  });

  /// Mengembalikan selisih durasi antara checkOutTime dan checkInTime.
  /// Bernilai null jika belum check-out (pulang).
  Duration? get totalHours {
    if (checkOutTime == null) return null;
    return checkOutTime!.difference(checkInTime);
  }

  AttendanceRecord copyWith({
    String? id,
    String? userId,
    DateTime? checkInTime,
    DateTime? checkOutTime,
    DateTime? date,
    String? location,
    String? notes,
    String? checkInPhotoPath,
    String? checkOutPhotoPath,
  }) {
    return AttendanceRecord(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      checkInTime: checkInTime ?? this.checkInTime,
      checkOutTime: checkOutTime ?? this.checkOutTime,
      date: date ?? this.date,
      location: location ?? this.location,
      notes: notes ?? this.notes,
      checkInPhotoPath: checkInPhotoPath ?? this.checkInPhotoPath,
      checkOutPhotoPath: checkOutPhotoPath ?? this.checkOutPhotoPath,
    );
  }

  Map<String, dynamic> toJson() {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    final dateString = '$year-$month-$day';

    return {
      'id': id,
      'user_id': userId,
      'check_in_time': checkInTime.toIso8601String(),
      'check_out_time': checkOutTime?.toIso8601String(),
      'date': dateString,
      'location': location,
      'notes': notes,
      'check_in_photo_path': checkInPhotoPath,
      'check_out_photo_path': checkOutPhotoPath,
    };
  }

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      checkInTime: DateTime.parse(json['check_in_time'] as String),
      checkOutTime: json['check_out_time'] != null
          ? DateTime.parse(json['check_out_time'] as String)
          : null,
      date: DateTime.parse(json['date'] as String),
      location: json['location'] as String?,
      notes: json['notes'] as String?,
      checkInPhotoPath: json['check_in_photo_path'] as String?,
      checkOutPhotoPath: json['check_out_photo_path'] as String?,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AttendanceRecord &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          userId == other.userId &&
          checkInTime == other.checkInTime &&
          checkOutTime == other.checkOutTime &&
          date == other.date &&
          location == other.location &&
          notes == other.notes &&
          checkInPhotoPath == other.checkInPhotoPath &&
          checkOutPhotoPath == other.checkOutPhotoPath;

  @override
  int get hashCode =>
      id.hashCode ^
      userId.hashCode ^
      checkInTime.hashCode ^
      checkOutTime.hashCode ^
      date.hashCode ^
      location.hashCode ^
      notes.hashCode ^
      checkInPhotoPath.hashCode ^
      checkOutPhotoPath.hashCode;
}
