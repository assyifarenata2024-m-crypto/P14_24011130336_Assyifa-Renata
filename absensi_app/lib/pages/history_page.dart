import 'package:flutter/material.dart';
import '../data/db_helper.dart';
import '../models/attendance.dart';
import '../services/attendance_service.dart';
import '../services/csv_export.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  DateTime _date = DateTime.now();
  List<Attendance> _items = [];

  String get _day => AttendanceService.dayFmt.format(_date);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await DbHelper.instance.attendanceByDate(_day);
    if (mounted) setState(() => _items = data);
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (d == null) return;
    setState(() => _date = d);
    await _load();
  }

  String _dur(Duration? d) => d == null
      ? 'belum check-out'
      : '${d.inHours} j ${d.inMinutes.remainder(60)} m';

  @override
  Widget build(BuildContext context) {
    final t = AttendanceService.timeFmt;
    return Column(
      children: [
        ListTile(
          leading: const Icon(Icons.calendar_month),
          title: Text('Tanggal: $_day'),
          subtitle: Text('${_items.length} karyawan hadir'),
          onTap: _pickDate,
          trailing: IconButton(
            tooltip: 'Ekspor CSV',
            icon: const Icon(Icons.ios_share),
            onPressed: _items.isEmpty ? null : () => exportCsv(_items, _day),
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: _items.isEmpty
              ? const Center(child: Text('Belum ada absensi'))
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView.builder(
                    itemCount: _items.length,
                    itemBuilder: (_, i) {
                      final a = _items[i];
                      final out = a.checkOut == null
                          ? '--:--'
                          : t.format(a.checkOut!);
                      return ListTile(
                        title: Text(a.employeeName),
                        subtitle: Text(
                            'Masuk ${t.format(a.checkIn)} • Pulang $out'),
                        trailing: Text(_dur(a.duration)),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}