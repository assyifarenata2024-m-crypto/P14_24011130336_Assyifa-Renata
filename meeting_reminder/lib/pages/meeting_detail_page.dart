import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../data/meeting_repository.dart';
import '../services/notification_service.dart';
import 'meeting_form_page.dart';

class MeetingDetailPage extends StatelessWidget {
  final int meetingId;
  const MeetingDetailPage({super.key, required this.meetingId});

  @override
  Widget build(BuildContext context) {
    final repo = MeetingRepository();
    return ValueListenableBuilder(
      valueListenable: repo.box.listenable(keys: [meetingId]),
      builder: (context, _, __) {
        final m = repo.byId(meetingId);
        if (m == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Meeting sudah dihapus')),
          );
        }

        final fmt = DateFormat('dd/MM/yyyy HH:mm');
        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail Meeting'),
            actions: [
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: m.done
                    ? null
                    : () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => MeetingFormPage(meeting: m)),
                        ),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(m.title,
                  style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(fmt.format(m.dateTime)),
                subtitle: Text('Pengingat: ${fmt.format(m.reminderAt)}'),
              ),
              if (m.repeatWeekly)
                const ListTile(
                  leading: Icon(Icons.repeat),
                  title: Text('Berulang setiap minggu'),
                ),
              ListTile(
                leading: const Icon(Icons.place),
                title: Text(m.location.isEmpty ? '-' : m.location),
              ),
              ListTile(
                leading: const Icon(Icons.notes),
                title: Text(m.description.isEmpty ? '-' : m.description),
              ),
              const SizedBox(height: 16),
              if (!m.done)
                FilledButton.icon(
                  icon: const Icon(Icons.check),
                  label: const Text('Tandai Selesai'),
                  onPressed: () async {
                    await NotificationService.cancel(m.id!);
                    await repo.update(m.copyWith(done: true));
                  },
                )
              else
                const Chip(
                  avatar: Icon(Icons.check_circle),
                  label: Text('Meeting selesai'),
                ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                icon: const Icon(Icons.calendar_month),
                label: const Text('Tambah ke Kalender'),
                onPressed: () {
                  final event = Event(
                    title: m.title,
                    description: m.description.isEmpty
                        ? 'Meeting terjadwal dari aplikasi meeting_reminder'
                        : m.description,
                    location: m.location,
                    startDate: m.dateTime,
                    endDate: m.dateTime.add(const Duration(hours: 1)),
                  );
                  Add2Calendar.addEvent2Cal(event);
                },
              ),
            ],
          ),
        );
      },
    );
  }
}