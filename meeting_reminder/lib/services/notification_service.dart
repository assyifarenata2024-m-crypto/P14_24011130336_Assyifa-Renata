import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:intl/intl.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../models/meeting.dart';

/// Fungsi top-level untuk menangani tombol aksi di background (Bonus 3)
@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse r) async {
  debugPrint(
      'BG TAP: actionId=${r.actionId}, id=${r.id}, payload=${r.payload}');
  try {
    if (r.actionId == 'snooze') {
      WidgetsFlutterBinding.ensureInitialized();
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta')); // WIB

      final plugin = FlutterLocalNotificationsPlugin();
      await plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(),
        ),
      );

      final id = int.tryParse(r.payload ?? '') ?? r.id ?? 0;
      final snoozeAt =
          tz.TZDateTime.now(tz.local).add(const Duration(minutes: 10));

      final android = plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final canExact = await android?.canScheduleExactNotifications() ?? false;

      await plugin.zonedSchedule(
        id: id,
        title: '(Snooze) Pengingat Meeting',
        body: 'Meeting akan dimulai dalam 10 menit lagi',
        scheduledDate: snoozeAt,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            'meeting_channel',
            'Pengingat Meeting',
            importance: Importance.max,
            priority: Priority.max,
            actions: [
              AndroidNotificationAction('detail', 'Lihat Detail',
                  showsUserInterface: true),
              AndroidNotificationAction('snooze', 'Snooze 10 menit',
                  showsUserInterface: false, cancelNotification: true),
            ],
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: canExact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
        payload: r.payload,
      );
      debugPrint('BG SNOOZE OK untuk id=$id pada $snoozeAt');
    }
  } catch (e, st) {
    debugPrint('BG SNOOZE ERROR: $e\n$st');
  }
}

class NotificationService {
  NotificationService._();
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _channelId = 'meeting_channel';
  static const _channelName = 'Pengingat Meeting';

  /// Diisi main.dart: dipanggil saat notifikasi / tombol aksi diketuk.
  static void Function(NotificationResponse r)? onResponse;

  static AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  static Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta')); // WIB

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (r) => onResponse?.call(r),
      onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
    );

    await _android?.createNotificationChannel(
      const AndroidNotificationChannel(
        _channelId,
        _channelName,
        description: 'Pengingat sebelum meeting dimulai',
        importance: Importance.max,
      ),
    );
  }

  /// Izin notifikasi (Android 13+) dan exact alarm (Android 12+).
  static Future<void> requestPermissions() async {
    final android = _android;
    if (android == null) return;
    await android.requestNotificationsPermission();
    final exact = await android.canScheduleExactNotifications() ?? false;
    if (!exact) await android.requestExactAlarmsPermission();
  }

  static Future<NotificationAppLaunchDetails?> launchDetails() =>
      _plugin.getNotificationAppLaunchDetails();

  static Future<AndroidScheduleMode> _mode() async {
    final exact = await _android?.canScheduleExactNotifications() ?? true;
    return exact
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
  }

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      importance: Importance.max,
      priority: Priority.max,
      actions: [
        AndroidNotificationAction('detail', 'Lihat Detail',
            showsUserInterface: true),
        AndroidNotificationAction('snooze', 'Snooze 10 menit',
            showsUserInterface: false, cancelNotification: true),
      ],
    ),
    iOS: DarwinNotificationDetails(),
  );

  static Future<void> _schedule(
    Meeting m,
    DateTime at,
    String title, {
    bool repeatWeekly = false,
  }) async {
    await _plugin.zonedSchedule(
      id: m.id!,
      title: title,
      body: '${DateFormat('HH:mm').format(m.dateTime)} • ${m.location}',
      scheduledDate: tz.TZDateTime.from(at, tz.local),
      notificationDetails: _details,
      androidScheduleMode: await _mode(),
      matchDateTimeComponents:
          repeatWeekly ? DateTimeComponents.dayOfWeekAndTime : null,
      payload: '${m.id}',
    );
  }

  /// false jika waktu pengingat sudah lewat.
  static Future<bool> scheduleMeeting(Meeting m) async {
    if (!m.reminderAt.isAfter(DateTime.now())) return false;
    await _schedule(
      m,
      m.reminderAt,
      '${m.title} (${m.reminderMinutes} menit lagi)',
      repeatWeekly: m.repeatWeekly,
    );
    return true;
  }

  static Future<void> snooze(Meeting m) => _schedule(
        m,
        DateTime.now().add(const Duration(minutes: 10)),
        '(Snooze) ${m.title}',
      );

  static Future<void> cancel(int id) => _plugin.cancel(id: id);

  static Future<List<PendingNotificationRequest>> pending() =>
      _plugin.pendingNotificationRequests();
}