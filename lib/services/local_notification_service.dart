import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/event.dart';

class LocalNotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();
  static bool _initialized = false;

  static Future<void> initialize() async {
    if (_initialized) return;

    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    final DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    final InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _plugin.initialize(initializationSettings);

    if (Platform.isAndroid) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _plugin.resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>();

      if (androidImplementation != null) {
        await androidImplementation.requestNotificationsPermission();
        await androidImplementation.requestExactAlarmsPermission();
      }
    }

    _initialized = true;
  }

  /// We generate a unique integer ID based on the event's String ID.
  /// One for the 1-day reminder, one for the 3-hour reminder.
  static int _getNotificationId(String eventId, int offset) {
    // Generate a hashcode and add the offset to make it unique per reminder
    return (eventId.hashCode.abs() * 10) + offset;
  }

  static Future<void> scheduleEventReminders(Event event) async {
    await initialize();

    final title = 'Event Reminder: ${event.eventName}';
    
    // 1 Day Reminder
    final oneDayBefore = event.eventDate.subtract(const Duration(days: 1));
    if (oneDayBefore.isAfter(DateTime.now())) {
      await _scheduleNotification(
        id: _getNotificationId(event.id, 1),
        title: title,
        body: 'Your catering event for ${event.clientName} is tomorrow!',
        scheduledDate: oneDayBefore,
      );
    }

    // 3 Hours Reminder
    final threeHoursBefore = event.eventDate.subtract(const Duration(hours: 3));
    if (threeHoursBefore.isAfter(DateTime.now())) {
      await _scheduleNotification(
        id: _getNotificationId(event.id, 2),
        title: title,
        body: 'Event starts in 3 hours at ${event.venue}.',
        scheduledDate: threeHoursBefore,
      );
    }
  }

  static Future<void> cancelEventReminders(Event event) async {
    await initialize();
    await _plugin.cancel(_getNotificationId(event.id, 1));
    await _plugin.cancel(_getNotificationId(event.id, 2));
  }

  static Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final tz.TZDateTime scheduledTzDate = tz.TZDateTime.from(scheduledDate, tz.local);
    
    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'madhuris_kitchen_reminders',
      'Event Reminders',
      channelDescription: 'Notifications for upcoming catering events',
      importance: Importance.max,
      priority: Priority.high,
    );
    
    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await _plugin.zonedSchedule(
      id,
      title,
      body,
      scheduledTzDate,
      platformChannelSpecifics,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await initialize();

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'madhuris_kitchen_otp',
      'OTP Notifications',
      channelDescription: 'Notifications containing registration OTP codes',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const DarwinNotificationDetails iOSPlatformChannelSpecifics =
        DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: iOSPlatformChannelSpecifics,
    );

    await _plugin.show(
      id,
      title,
      body,
      platformChannelSpecifics,
    );
  }
}
