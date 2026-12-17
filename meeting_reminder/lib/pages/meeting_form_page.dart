import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/meeting_repository.dart';
import '../models/meeting.dart';
import '../services/notification_service.dart';

class MeetingFormPage extends StatefulWidget {
  final Meeting? meeting; // null = tambah baru
  const MeetingFormPage({super.key, this.meeting});

  @override
  State<MeetingFormPage> createState() => _MeetingFormPageState();
}

class _MeetingFormPageState extends State<MeetingFormPage> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.meeting?.title);
  late final _location =
      TextEditingController(text: widget.meeting?.location);
  late final _desc =
      TextEditingController(text: widget.meeting?.description);
  late DateTime _dateTime = widget.meeting?.dateTime ??
      DateTime.now().add(const Duration(hours: 1));
  late int _reminder = widget.meeting?.reminderMinutes ?? 15;
  late bool _repeatWeekly = widget.meeting?.repeatWeekly ?? false;

  static const _options = [1, 5, 10, 15, 30, 60]; // 1 = untuk uji

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickDateTime() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _dateTime,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d == null || !mounted) return;

    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dateTime),
    );
    if (t == null) return;

    setState(() =>
        _dateTime = DateTime(d.year, d.month, d.day, t.hour, t.minute));
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    final repo = MeetingRepository();
    var m = Meeting(
      id: widget.meeting?.id,
      title: _title.text.trim(),
      location: _location.text.trim(),
      description: _desc.text.trim(),
      dateTime: _dateTime,
      reminderMinutes: _reminder,
      repeatWeekly: _repeatWeekly,
    );

    if (m.id == null) {
      m = m.copyWith(id: await repo.add(m));
    } else {
      await NotificationService.cancel(m.id!); // batalkan jadwal lama
      await repo.update(m);
    }

    final ok = await NotificationService.scheduleMeeting(m);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(ok
          ? (_repeatWeekly
              ? 'Pengingat mingguan dijadwalkan $_reminder menit sebelum meeting'
              : 'Pengingat dijadwalkan $_reminder menit sebelum meeting')
          : 'Tersimpan, tetapi waktu pengingat sudah lewat'),
    ));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.meeting == null ? 'Tambah Meeting' : 'Edit Meeting'),
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(labelText: 'Judul *'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            TextFormField(
              controller: _location,
              decoration: const InputDecoration(labelText: 'Lokasi'),
            ),
            TextFormField(
              controller: _desc,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Deskripsi'),
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.schedule),
              title: Text(DateFormat('dd/MM/yyyy HH:mm').format(_dateTime)),
              subtitle: const Text('Ketuk untuk mengubah tanggal & jam'),
              onTap: _pickDateTime,
            ),
            DropdownButtonFormField<int>(
              initialValue: _reminder,
              decoration:
                  const InputDecoration(labelText: 'Ingatkan sebelum'),
              items: [
                for (final o in _options)
                  DropdownMenuItem(value: o, child: Text('$o menit')),
              ],
              onChanged: (v) => setState(() => _reminder = v ?? 15),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.repeat),
              title: const Text('Ulangi setiap minggu'),
              subtitle: const Text('Pengingat otomatis berulang tiap minggu'),
              value: _repeatWeekly,
              onChanged: (v) => setState(() => _repeatWeekly = v),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save),
              label: const Text('Simpan & Jadwalkan Pengingat'),
            ),
          ],
        ),
      ),
    );
  }
}