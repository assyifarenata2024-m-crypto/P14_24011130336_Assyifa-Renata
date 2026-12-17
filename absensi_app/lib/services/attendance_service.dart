import 'dart:convert';
import 'package:intl/intl.dart';
import '../data/db_helper.dart';

enum ScanStatus { checkIn, checkOut, rejected }

class ScanResult {
  final ScanStatus status;
  final String message;
  const ScanResult(this.status, this.message);
}

class AttendanceService {
  final _db = DbHelper.instance;
  static final dayFmt = DateFormat('yyyy-MM-dd');
  static final timeFmt = DateFormat('HH:mm');

  Future<ScanResult> process(String raw) async {
    // 1. Parse payload JSON
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return const ScanResult(
          ScanStatus.rejected, 'QR ini bukan kartu absensi');
    }

    if (decoded is! Map<String, dynamic>) {
      return const ScanResult(ScanStatus.rejected, 'Format QR salah');
    }

    final id = decoded['employee_id'];
    final code = decoded['code'];
    if (id is! int || code is! String) {
      return const ScanResult(ScanStatus.rejected, 'Data QR tidak lengkap');
    }

    // 2. Validasi karyawan: id dan kode harus cocok
    final emp = await _db.employeeById(id);
    if (emp == null || emp.code != code) {
      return const ScanResult(
          ScanStatus.rejected, 'Karyawan tidak terdaftar');
    }

    // 3. Tentukan check-in / check-out
    final now = DateTime.now();
    final today = dayFmt.format(now);
    final att = await _db.attendanceOf(id, today);

    if (att == null) {
      await _db.insertCheckIn(id, today, now);
      return ScanResult(ScanStatus.checkIn,
          '${emp.name} check-in pukul ${timeFmt.format(now)}');
    }

    if (att.checkOut == null) {
      // cegah scan ganda tak sengaja tepat setelah check-in
      if (now.difference(att.checkIn) < const Duration(minutes: 1)) {
        return ScanResult(ScanStatus.rejected,
            '${emp.name} baru saja check-in. Tunggu 1 menit.');
      }
      await _db.updateCheckOut(att.id, now);
      return ScanResult(ScanStatus.checkOut,
          '${emp.name} check-out pukul ${timeFmt.format(now)}');
    }

    return ScanResult(ScanStatus.rejected,
        '${emp.name} sudah check-in dan check-out hari ini');
  }
}