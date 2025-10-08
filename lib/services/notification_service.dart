import 'dart:developer' as developer;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:rxdart/rxdart.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();
  static final onNotifications = BehaviorSubject<String?>();
  static bool _isInitialized = false;

  // Store notification IDs for management
  static final List<int> _scheduledNotificationIds = [];

  static Future<NotificationAppLaunchDetails?> initialize() async {
    if (_isInitialized) return null;

    // Get launch details first - this is crucial for cold start
    final NotificationAppLaunchDetails? launchDetails =
        await _notifications.getNotificationAppLaunchDetails();

    // Initialize timezone database
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Dhaka'));
    developer.log("Scheduled at ${DateTime.now().timeZoneName}");

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestSoundPermission: true,
      requestBadgePermission: true,
      requestAlertPermission: true,
    );

    const settings = InitializationSettings(android: android, iOS: ios);

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: (details) {
        final payload = details.payload;
        developer.log("Notification tapped with payload: $payload");
        onNotifications.add(payload);
      },
    );

    _isInitialized = true;
    await requestPermissions();
    await _createNotificationChannel();

    return launchDetails;
  }

  static Future<void> _createNotificationChannel() async {
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'scheduled_channel',
      'Scheduled Notifications',
      description: 'Channel for scheduled notifications',
      importance: Importance.high,
      playSound: true,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(channel);
  }

  static Future<void> requestPermissions() async {
    await _notifications
        .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin
        >()
        ?.requestPermissions(alert: true, badge: true, sound: true);

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestExactAlarmsPermission()
        .onError((error, stackTrace) {
          developer.log("$error");
          return false;
        });
  }

  static Future<NotificationDetails> get notificationDetails async {
    return const NotificationDetails(
      android: AndroidNotificationDetails(
        'scheduled_channel',
        'Scheduled Notifications',
        channelDescription: 'Channel for scheduled notifications',
        importance: Importance.high,
        priority: Priority.high,
        playSound: true,
      ),
      iOS: DarwinNotificationDetails(sound: 'default'),
    );
  }

  static Future<void> showNotification({
    int id = 0,
    String? title,
    String? body,
    String? payload,
  }) async {
    await _notifications.show(
      id,
      title,
      body,
      await notificationDetails,
      payload: payload,
    );
  }

  static Future<void> showScheduledNotification({
    int id = 0,
    String? title,
    String? body,
    String? payload,
    required int secondsFromNow,
  }) async {
    final scheduledDate = tz.TZDateTime.now(
      tz.local,
    ).add(Duration(seconds: secondsFromNow));

    // Store the notification ID
    if (!_scheduledNotificationIds.contains(id)) {
      _scheduledNotificationIds.add(id);
    }

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledDate,
      await notificationDetails,
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    developer.log("Scheduled notification with ID: $id");
    developer.log("Current scheduled IDs: $_scheduledNotificationIds");
  }

  static Future<void> showScheduledNotificationWithDateTime({
    int id = 0,
    String? title,
    String? body,
    String? payload,
    required DateTime scheduleDate,
  }) async {
    final tzScheduleDate = tz.TZDateTime.from(scheduleDate, tz.local);

    // Store the notification ID
    if (!_scheduledNotificationIds.contains(id)) {
      _scheduledNotificationIds.add(id);
    }

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      tzScheduleDate,
      await notificationDetails,
      payload: payload,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );

    developer.log("Scheduled notification with ID: $id");
    developer.log("Current scheduled IDs: $_scheduledNotificationIds");
  }

  // NEW: Cancel a specific notification by ID
  static Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id);
    _scheduledNotificationIds.remove(id);
    developer.log("Cancelled notification with ID: $id");
    developer.log("Remaining scheduled IDs: $_scheduledNotificationIds");
  }

  // NEW: Cancel all pending notifications
  static Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
    _scheduledNotificationIds.clear();
    developer.log("Cancelled all notifications");
  }

  // NEW: Get list of pending notification requests
  static Future<List<PendingNotificationRequest>>
  getPendingNotifications() async {
    return await _notifications.pendingNotificationRequests();
  }

  // NEW: Get scheduled notification IDs
  static List<int> getScheduledNotificationIds() {
    return List.from(_scheduledNotificationIds);
  }
}
