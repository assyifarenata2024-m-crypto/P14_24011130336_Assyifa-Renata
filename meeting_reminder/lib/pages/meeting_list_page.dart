import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
import '../data/meeting_repository.dart';
import '../services/notification_service.dart';
import 'meeting_detail_page.dart';
import 'meeting_form_page.dart';

class MeetingListPage extends StatefulWidget {
  const MeetingListPage({super.key});

  @override
  State<MeetingListPage> createState() => _MeetingListPageState();
}

class _MeetingListPageState extends State<MeetingListPage> {
  final _repo = MeetingRepository();
  final _removed = <int>{};
  final _fmt = DateFormat('EEE, dd MMM yyyy HH:mm');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => NotificationService.requestPermissions());
  }

  Future<void> _showPending() async {
    final list = await NotificationService.pending();
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${list.length} notifikasi terjadwal'),
        content: Text(list.isEmpty
            ? 'Tidak ada notifikasi aktif'
            : list.map((p) => '#${p.id} ${p.title}').join('\n')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal Meeting'),
        actions: [
          IconButton(
            tooltip: 'Notifikasi terjadwal',
            icon: const Icon(Icons.notifications_active),
            onPressed: _showPending,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const MeetingFormPage())),
        icon: const Icon(Icons.add),
        label: const Text('Meeting'),
      ),
      body: ValueListenableBuilder(
        valueListenable: _repo.box.listenable(),
        builder: (context, _, __) {
          final items = _repo
              .all()
              .where((m) => !_removed.contains(m.id))
              .toList();

          if (items.isEmpty) {
            return const Center(child: Text('Belum ada jadwal meeting'));
          }

          return ListView.builder(
            padding: const EdgeInsets.only(bottom: 88),
            itemCount: items.length,
            itemBuilder: (context, i) {
              final m = items[i];
              return Dismissible(
                key: ValueKey(m.id),
                direction: DismissDirection.endToStart,
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 24),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (_) {
                  setState(() => _removed.add(m.id!));
                  NotificationService.cancel(m.id!);
                  _repo.delete(m.id!);
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('"${m.title}" dihapus')));
                },
                child: ListTile(
                  leading: Icon(
                    m.done ? Icons.check_circle : Icons.event,
                    color: m.done ? Colors.grey : Colors.teal,
                  ),
                  title: Text(
                    m.title,
                    style: TextStyle(
                      decoration:
                          m.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  subtitle: Text('${_fmt.format(m.dateTime)}\n'
                      '${m.location} • pengingat ${m.reminderMinutes} mnt'),
                  isThreeLine: true,
                  trailing: m.isToday && !m.done
                      ? const Chip(label: Text('Hari ini'))
                      : null,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => MeetingDetailPage(meetingId: m.id!)),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}