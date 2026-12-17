import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../models/attendance.dart';
import 'attendance_service.dart';

Future<void> exportCsv(List<Attendance> items, String date) async {
  final t = AttendanceService.timeFmt;
  final buf = StringBuffer('nama,tanggal,check_in,check_out,durasi_menit\n');
  for (final a in items) {
    buf.writeln([
      '"${a.employeeName}"',
      a.date,
      t.format(a.checkIn),
      a.checkOut == null ? '' : t.format(a.checkOut!),
      a.duration?.inMinutes ?? '',
    ].join(','));
  }

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/absensi_$date.csv');
  await file.writeAsString(buf.toString());

  await SharePlus.instance.share(ShareParams(
    subject: 'Laporan absensi $date',
    files: [XFile(file.path, mimeType: 'text/csv')],
  ));
}