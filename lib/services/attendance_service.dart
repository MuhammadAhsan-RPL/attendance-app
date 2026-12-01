import 'dart:async';
import 'dart:convert';
import 'package:attendance_app/models/attendance_record.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Layanan untuk mengelola pencatatan presensi pengguna di penyimpanan lokal.
class AttendanceService {
  static const String _storageKey = 'local_attendance_records_v1';

  List<AttendanceRecord> _records = [];
  bool _isInitialized = false;
  Completer<void>? _initCompleter;

  final StreamController<void> _changeController =
      StreamController<void>.broadcast();

  AttendanceService();

  /// Memastikan cache memori telah dimuat dari SharedPreferences.
  Future<void> _ensureInitialized() async {
    if (_isInitialized) return;

    if (_initCompleter != null) {
      return _initCompleter!.future;
    }

    _initCompleter = Completer<void>();
    try {
      await _initStorage();
      _isInitialized = true;
      _initCompleter!.complete();
    } catch (e) {
      _initCompleter!.completeError(e);
      _initCompleter = null;
      rethrow;
    }
  }

  /// Memuat data dari SharedPreferences ke cache memori.
  Future<void> _initStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_storageKey);

    if (jsonString != null && jsonString.isNotEmpty) {
      final List<dynamic> decoded = jsonDecode(jsonString) as List<dynamic>;
      _records = decoded
          .map((item) => AttendanceRecord.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      _records = [];
    }
  }

  /// Menyimpan ulang seluruh cache memori ke SharedPreferences.
  Future<void> _persistRecords() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _records.map((record) => record.toJson()).toList();
    final jsonString = jsonEncode(jsonList);

    final success = await prefs.setString(_storageKey, jsonString);
    if (!success) {
      throw Exception('Gagal menyimpan data presensi ke penyimpanan lokal.');
    }
  }

  /// Memberitahu listener bahwa ada perubahan data.
  void _emitUpdates() {
    if (!_changeController.isClosed) {
      _changeController.add(null);
    }
  }

  /// Mengambil stream daftar riwayat presensi berdasarkan userId.
  /// Isolasi akun: wajib difilter userId == uid secara ketat.
  Stream<List<AttendanceRecord>> getAttendanceRecords(String userId) {
    if (userId.isEmpty) {
      throw ArgumentError('userId tidak boleh kosong.');
    }

    return _AttendanceStream<List<AttendanceRecord>>(
      ensureInitialized: _ensureInitialized,
      getCurrent: () {
        return _records.where((record) => record.userId == userId).toList();
      },
      changes: _changeController.stream,
    );
  }

  /// Mengambil stream presensi hari ini untuk userId tertentu.
  Stream<AttendanceRecord?> getTodayRecordStream(String userId) {
    if (userId.isEmpty) {
      throw ArgumentError('userId tidak boleh kosong.');
    }

    return _AttendanceStream<AttendanceRecord?>(
      ensureInitialized: _ensureInitialized,
      getCurrent: () {
        final now = DateTime.now();
        final matches = _records.where((record) =>
            record.userId == userId &&
            record.date.year == now.year &&
            record.date.month == now.month &&
            record.date.day == now.day);
        return matches.isEmpty ? null : matches.first;
      },
      changes: _changeController.stream,
    );
  }

  /// Membuat record presensi baru dan mengembalikan ID record.
  /// Satu record per pengguna per tanggal.
  Future<String> createAttendanceRecord(AttendanceRecord record) async {
    if (record.userId.isEmpty) {
      throw ArgumentError('userId tidak boleh kosong.');
    }

    await _ensureInitialized();

    final hasTodayRecord = _records.any((existing) =>
        existing.userId == record.userId &&
        existing.date.year == record.date.year &&
        existing.date.month == record.date.month &&
        existing.date.day == record.date.day);

    if (hasTodayRecord) {
      throw StateError('Presensi hari ini sudah ada.');
    }

    final newId = DateTime.now().microsecondsSinceEpoch.toString();
    final newRecord = record.copyWith(id: newId);

    _records.add(newRecord);

    try {
      await _persistRecords();
    } catch (e) {
      // Rollback cache memori jika penyimpanan gagal
      _records.removeWhere((item) => item.id == newId);
      rethrow;
    }

    _emitUpdates();
    return newId;
  }

  /// Memperbarui record presensi yang sudah ada (misalnya saat Pulang).
  Future<void> updateAttendanceRecord(AttendanceRecord record) async {
    if (record.userId.isEmpty) {
      throw ArgumentError('userId tidak boleh kosong.');
    }

    await _ensureInitialized();

    final index = _records.indexWhere((existing) => existing.id == record.id);
    if (index == -1) {
      throw StateError('Data presensi tidak ditemukan.');
    }

    final previousRecord = _records[index];
    _records[index] = record;

    try {
      await _persistRecords();
    } catch (e) {
      // Rollback cache jika penyimpanan gagal
      _records[index] = previousRecord;
      rethrow;
    }

    _emitUpdates();
  }

  /// Menutup stream controller.
  void dispose() {
    _changeController.close();
  }
}

/// Helper Stream kustom agar langsung mengirimkan nilai terkini saat di-subscribe
/// dan mendukung banyak pendengar (broadcast).
class _AttendanceStream<T> extends Stream<T> {
  final Future<void> Function() ensureInitialized;
  final T Function() getCurrent;
  final Stream<void> changes;

  _AttendanceStream({
    required this.ensureInitialized,
    required this.getCurrent,
    required this.changes,
  });

  @override
  StreamSubscription<T> listen(
    void Function(T event)? onData, {
    Function? onError,
    void Function()? onDone,
    bool? cancelOnError,
  }) {
    final controller = StreamController<T>(sync: true);
    StreamSubscription<void>? changeSubscription;

    void pushCurrent() {
      if (!controller.isClosed) {
        try {
          controller.add(getCurrent());
        } catch (e, st) {
          controller.addError(e, st);
        }
      }
    }

    ensureInitialized().then((_) {
      pushCurrent();
      changeSubscription = changes.listen(
        (_) => pushCurrent(),
        onError: (err, st) {
          if (!controller.isClosed) {
            controller.addError(err, st);
          }
        },
      );
    }).catchError((e, st) {
      if (!controller.isClosed) {
        controller.addError(e, st);
      }
    });

    controller.onCancel = () {
      changeSubscription?.cancel();
    };

    return controller.stream.listen(
      onData,
      onError: onError,
      onDone: onDone,
      cancelOnError: cancelOnError,
    );
  }
}
