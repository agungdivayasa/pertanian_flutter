import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();
  final FlutterLocalNotificationsPlugin plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await plugin.initialize(settings);
    final androidPlugin = plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();
  }

  Future<void> schedule({required int id, required String title, required String body, required DateTime date}) async {
    if (!date.isAfter(DateTime.now())) return;
    await plugin.zonedSchedule(
      id, title, body, tz.TZDateTime.from(date, tz.local),
      const NotificationDetails(android: AndroidNotificationDetails(
        'tani_reminders', 'Pengingat Pertanian',
        channelDescription: 'Pengingat jadwal pupuk dan penyiraman',
        importance: Importance.max, priority: Priority.high,
      )),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  Future<void> cancel(int id) => plugin.cancel(id);
}
