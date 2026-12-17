import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'data/meeting_repository.dart';
import 'pages/meeting_detail_page.dart';
import 'pages/meeting_list_page.dart';
import 'services/notification_service.dart';

final navigatorKey = GlobalKey<NavigatorState>();
final messengerKey = GlobalKey<ScaffoldMessengerState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  await Hive.openBox(MeetingRepository.boxName);
  await NotificationService.init();
  NotificationService.onResponse = handleNotification;

  runApp(const MeetingApp());

  // Aplikasi diluncurkan dari notifikasi saat tertutup?
  final launch = await NotificationService.launchDetails();
  final r = launch?.notificationResponse;
  if ((launch?.didNotificationLaunchApp ?? false) && r != null) {
    WidgetsBinding.instance
        .addPostFrameCallback((_) => handleNotification(r));
  }
}

void handleNotification(NotificationResponse r) {
  final id = int.tryParse(r.payload ?? '');
  if (id == null) return;
  final meeting = MeetingRepository().byId(id);
  if (meeting == null) return;

  if (r.actionId == 'snooze') {
    NotificationService.snooze(meeting);
    messengerKey.currentState?.showSnackBar(
        const SnackBar(content: Text('Diingatkan lagi dalam 10 menit')));
    return;
  }

  // ketuk badan notifikasi atau tombol 'Lihat Detail'
  navigatorKey.currentState?.push(MaterialPageRoute(
    builder: (_) => MeetingDetailPage(meetingId: id),
  ));
}

class MeetingApp extends StatelessWidget {
  const MeetingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      scaffoldMessengerKey: messengerKey,
      debugShowCheckedModeBanner: false,
      title: 'Meeting Reminder',
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      home: const MeetingListPage(),
    );
  }
}