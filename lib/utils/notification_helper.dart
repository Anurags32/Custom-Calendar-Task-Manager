import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();
  static bool _isInitialized = false;

  static Future<bool> init() async {
    if (_isInitialized) return true;

    try {
      tz.initializeTimeZones();
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const ios = DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const settings = InitializationSettings(android: android, iOS: ios);

      final initialized = await _notifications.initialize(
        settings,
        onDidReceiveNotificationResponse: (details) {
          print('Notification tapped: ${details.payload}');
        },
      );

      if (initialized == true) {
        await _createNotificationChannel();
        _isInitialized = true;
        print('Notification service initialized successfully');
        return true;
      } else {
        print('Failed to initialize notification service');
        return false;
      }
    } catch (e) {
      print('Error initializing notification service: $e');
      return false;
    }
  }

  static Future<void> _createNotificationChannel() async {
    const androidChannel = AndroidNotificationChannel(
      'task_reminders',
      'Task Reminders',
      description: 'Notifications for task reminders',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
      enableLights: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  static Future<bool> showNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    try {
      if (!_isInitialized) {
        final initialized = await init();
        if (!initialized) {
          print('Cannot schedule notification: service not initialized');
          return false;
        }
      }
      final now = DateTime.now();
      if (scheduledDate.isBefore(now)) {
        print(
            'Cannot schedule notification for past time: $scheduledDate (now: $now)');
        return false;
      }
      final oneYearFromNow = now.add(Duration(days: 365));
      if (scheduledDate.isAfter(oneYearFromNow)) {
        print(
            'Cannot schedule notification too far in the future: $scheduledDate');
        return false;
      }

      final scheduledTZ = tz.TZDateTime.from(scheduledDate, tz.local);

      print('Scheduling notification for: $scheduledTZ');
      print('Current time: ${tz.TZDateTime.now(tz.local)}');
      print(
          'Time difference: ${scheduledTZ.difference(tz.TZDateTime.now(tz.local)).inMinutes} minutes');

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        scheduledTZ,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'task_reminders',
            'Task Reminders',
            channelDescription: 'Notifications for task reminders',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            enableLights: true,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            sound: 'default',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'task_reminder_$id',
      );

      print('Notification scheduled successfully for ID: $id');
      return true;
    } catch (e) {
      print('Error scheduling notification: $e');
      print('Error details: ${e.toString()}');
      return false;
    }
  }

  static Future<bool> showImmediateNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    try {
      if (!_isInitialized) {
        final initialized = await init();
        if (!initialized) {
          print('Cannot show notification: service not initialized');
          return false;
        }
      }

      await _notifications.show(
        id,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'task_reminders',
            'Task Reminders',
            channelDescription: 'Notifications for task reminders',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            enableLights: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        payload: 'task_reminder_$id',
      );

      print('Immediate notification shown successfully for ID: $id');
      return true;
    } catch (e) {
      print('Error showing immediate notification: $e');
      return false;
    }
  }

  static Future<bool> testScheduledNotification({
    required int id,
    required String title,
    required String body,
    int delaySeconds = 10,
  }) async {
    try {
      if (!_isInitialized) {
        final initialized = await init();
        if (!initialized) {
          print('Cannot schedule test notification: service not initialized');
          return false;
        }
      }

      final scheduledDate = DateTime.now().add(Duration(seconds: delaySeconds));
      final scheduledTZ = tz.TZDateTime.from(scheduledDate, tz.local);

      print(
          'Testing scheduled notification for: $scheduledTZ (${delaySeconds} seconds from now)');

      await _notifications.zonedSchedule(
        id,
        title,
        body,
        scheduledTZ,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'task_reminders',
            'Task Reminders',
            channelDescription: 'Notifications for task reminders',
            importance: Importance.high,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            enableLights: true,
            icon: '@mipmap/ic_launcher',
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
            sound: 'default',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        payload: 'test_reminder_$id',
      );

      print('Test scheduled notification set successfully for ID: $id');
      return true;
    } catch (e) {
      print('Error scheduling test notification: $e');
      print('Error details: ${e.toString()}');
      return false;
    }
  }

  static Future<bool> cancelNotification(int id) async {
    try {
      await _notifications.cancel(id);
      print('Notification cancelled for ID: $id');
      return true;
    } catch (e) {
      print('Error canceling notification: $e');
      return false;
    }
  }

  static Future<bool> cancelAllNotifications() async {
    try {
      await _notifications.cancelAll();
      print('All notifications cancelled');
      return true;
    } catch (e) {
      print('Error canceling all notifications: $e');
      return false;
    }
  }

  static Future<List<PendingNotificationRequest>>
      getPendingNotifications() async {
    try {
      return await _notifications.pendingNotificationRequests();
    } catch (e) {
      print('Error getting pending notifications: $e');
      return [];
    }
  }

  static void printTimezoneInfo() {
    try {
      print('Current timezone: ${tz.local.name}');
      print('Current time: ${tz.TZDateTime.now(tz.local)}');
      print('System time: ${DateTime.now()}');
    } catch (e) {
      print('Error getting timezone info: $e');
    }
  }

  static void printExactAlarmInfo() {
    print('Using exact alarm scheduling mode for precise timing');
    print('Notifications will appear at the exact time specified');
  }
}
