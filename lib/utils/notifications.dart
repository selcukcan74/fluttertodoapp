import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import '../main.dart';

Future<void> scheduleNotification(
  int id,
  String title,
  DateTime scheduledDate,
) async {
  final tzDate = tz.TZDateTime.from(scheduledDate, tz.local);

  await flutterLocalNotificationsPlugin.zonedSchedule(
    id,
    'Görev Hatırlatma',
    title,
    tzDate,
    const NotificationDetails(
      android: AndroidNotificationDetails(
        'task_channel',
        'Görev Hatırlatma',
        channelDescription: 'Görevlerin hatırlatılacağı kanal',
        importance: Importance.max,
        priority: Priority.high,
      ),
    ),
    androidAllowWhileIdle: true,
    uiLocalNotificationDateInterpretation:
        UILocalNotificationDateInterpretation.absoluteTime,
  );
}
