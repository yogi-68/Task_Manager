import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

/// Payload JSON shape:
/// { "taskId": 42, "type": "reminder" | "alarm" | "alarm_snooze", "title": "...", "body": "..." }
class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // Callback for handling notification taps (set from main.dart)
  void Function(String? payload)? _onSelectNotification;

  Future<void> initialize({void Function(String? payload)? onSelectNotification}) async {
    tz.initializeTimeZones();
    _onSelectNotification = onSelectNotification;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTap,
      onDidReceiveBackgroundNotificationResponse: _onNotificationTap,
    );

    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    // Request notification permission
    final notificationStatus = await Permission.notification.request();
    print('📱 Notification permission: $notificationStatus');
    
    // Request exact alarm permission (Android 12+)
    if (await Permission.scheduleExactAlarm.isDenied) {
      final alarmStatus = await Permission.scheduleExactAlarm.request();
      print('⏰ Exact alarm permission: $alarmStatus');
    }

    // For Android 13+, also request POST_NOTIFICATIONS
    await _notifications.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  @pragma('vm:entry-point')
  static void _onNotificationTap(NotificationResponse response) {
    // When tapping notification -> app receives payload
    final instance = NotificationService();
    instance._onSelectNotification?.call(response.payload);
  }

  // Notification ID generators
  int _reminderId(int taskId) => taskId * 10 + 1;
  int _alarmId(int taskId) => taskId * 10 + 2;
  int _snoozeId(int taskId) => taskId * 10 + 3;

  // Notification channel details
  AndroidNotificationDetails _alarmAndroidDetails() {
    return const AndroidNotificationDetails(
      'task_alarm_channel',
      'Task Alarms',
      channelDescription: 'Alarm notifications for scheduled tasks',
      importance: Importance.max,
      priority: Priority.max,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      color: Color(0xFFDC3545),
      ledColor: Color(0xFFDC3545),
      ledOnMs: 1000,
      ledOffMs: 500,
      fullScreenIntent: true,
      ticker: 'Task Alarm',
    );
  }

  AndroidNotificationDetails _reminderAndroidDetails() {
    return const AndroidNotificationDetails(
      'task_reminder_channel',
      'Task Reminders',
      channelDescription: '2-minute reminders before a task',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
      enableVibration: true,
      enableLights: true,
      color: Color(0xFF2196F3),
      ledColor: Color(0xFF2196F3),
      ledOnMs: 500,
      ledOffMs: 500,
    );
  }

  NotificationDetails _alarmDetails() => NotificationDetails(
        android: _alarmAndroidDetails(),
        iOS: const DarwinNotificationDetails(
          presentSound: true,
          presentAlert: true,
          presentBadge: true,
          interruptionLevel: InterruptionLevel.critical,
        ),
      );

  NotificationDetails _reminderDetails() => NotificationDetails(
        android: _reminderAndroidDetails(),
        iOS: const DarwinNotificationDetails(
          presentSound: true,
          presentAlert: true,
          presentBadge: true,
          interruptionLevel: InterruptionLevel.active,
        ),
      );

  /// Schedule reminder (2 minutes before) and alarm at exact time
  Future<void> scheduleReminderAndAlarm({
    required int taskId,
    required String title,
    required String body,
    required DateTime alarmTime,
    Duration reminderOffset = const Duration(minutes: 2),
  }) async {
    try {
      print('📅 Scheduling notifications for: $title');
      print('   Alarm time: $alarmTime');

      final now = DateTime.now();
      if (alarmTime.isBefore(now)) {
        print('   ⚠️ Task is in the past, skipping notifications');
        return;
      }

      // Cancel any previous notifications for this task
      await cancelNotificationsForTask(taskId);

      final alarmTz = tz.TZDateTime.from(alarmTime, tz.local);
      final reminderTz = alarmTz.subtract(reminderOffset);

      // Schedule reminder (if in future)
      if (reminderTz.isAfter(tz.TZDateTime.now(tz.local))) {
        print('   ✅ Scheduling 2-min reminder (ID: ${_reminderId(taskId)})');
        final payload = _createPayload(taskId, 'reminder', title, body);
        
        await _notifications.zonedSchedule(
          _reminderId(taskId),
          '$title — reminder',
          'Starts at ${_formatTime(alarmTz)} — $body',
          reminderTz,
          _reminderDetails(),
          payload: payload,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }

      // Schedule alarm at exact time (if in future)
      if (alarmTz.isAfter(tz.TZDateTime.now(tz.local))) {
        print('   ✅ Scheduling exact alarm (ID: ${_alarmId(taskId)})');
        final payload = _createPayload(taskId, 'alarm', title, body);
        
        await _notifications.zonedSchedule(
          _alarmId(taskId),
          '🔔 $title',
          body,
          alarmTz,
          _alarmDetails(),
          payload: payload,
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      }

      print('   ✅ Notifications scheduled successfully!');
    } catch (e) {
      print('❌ Error scheduling notifications: $e');
    }
  }

  /// Legacy method for backward compatibility
  Future<void> scheduleTaskNotifications({
    required int taskId,
    required String title,
    required String description,
    required String date,
    required String time,
  }) async {
    try {
      print('📋 scheduleTaskNotifications called:');
      print('   TaskID: $taskId, Title: $title');
      print('   Date: $date, Time: $time');
      
      final scheduledTime = _parseDateTime(date, time);
      print('   Parsed DateTime: $scheduledTime');
      
      await scheduleReminderAndAlarm(
        taskId: taskId,
        title: title,
        body: description,
        alarmTime: scheduledTime,
      );
    } catch (e) {
      print('❌ Error scheduling task notifications: $e');
      print('   Stack trace: ${StackTrace.current}');
    }
  }

  

  /// Create JSON payload for notifications
  String _createPayload(int taskId, String type, String title, String body) {
    return '{"taskId":$taskId,"type":"$type","title":"$title","body":"$body"}';
  }

  /// Format time for display
  String _formatTime(tz.TZDateTime dt) {
    final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final ampm = dt.hour >= 12 ? 'PM' : 'AM';
    final m = dt.minute.toString().padLeft(2, '0');
    return '$h:$m $ampm';
  }

  /// Snooze: schedule a one-off alarm for [minutes] minutes from now
  Future<void> snoozeTask({
    required int taskId,
    required String title,
    required String body,
    int minutes = 5,
  }) async {
    try {
      print('😴 Snoozing task $taskId for $minutes minutes...');
      final dt = tz.TZDateTime.now(tz.local).add(Duration(minutes: minutes));
      
      // Cancel any existing snooze for this task
      await _notifications.cancel(_snoozeId(taskId));

      final payload = _createPayload(taskId, 'alarm_snooze', title, body);
      
      await _notifications.zonedSchedule(
        _snoozeId(taskId),
        '🔔 $title — Snoozed',
        body,
        dt,
        _alarmDetails(),
        payload: payload,
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );

      print('   ✅ Snoozed until ${_formatTime(dt)}');
    } catch (e) {
      print('❌ Error snoozing task: $e');
    }
  }

  /// Cancel reminder/alarm/snooze for a given task id
  Future<void> cancelNotificationsForTask(int taskId) async {
    try {
      await _notifications.cancel(_reminderId(taskId));
      await _notifications.cancel(_alarmId(taskId));
      await _notifications.cancel(_snoozeId(taskId));
      print('   🗑️ Cancelled notifications for task $taskId');
    } catch (e) {
      print('❌ Error cancelling notifications: $e');
    }
  }

  DateTime _parseDateTime(String date, String time) {
    try {
      // Parse date (format: MMM dd, yyyy)
      final dateFormat = DateFormat('MMM dd, yyyy');
      final parsedDate = dateFormat.parse(date);
      
      // Parse time (format: h:mm AM/PM)
      final timeFormat = DateFormat.jm();
      final parsedTime = timeFormat.parse(time);
      
      return DateTime(
        parsedDate.year,
        parsedDate.month,
        parsedDate.day,
        parsedTime.hour,
        parsedTime.minute,
      );
    } catch (e) {
      print('Error parsing date/time: $e, date: $date, time: $time');
      return DateTime.now();
    }
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }

  // Test notification to verify setup
  Future<void> showTestNotification() async {
    print('🧪 Showing test notification...');
    
    const androidDetails = AndroidNotificationDetails(
      'task_channel',
      'Task Notifications',
      channelDescription: 'Notifications for scheduled tasks',
      importance: Importance.max,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    await _notifications.show(
      999,
      '✅ Notifications Working!',
      'Your task reminders and alarms are set up correctly.',
      notificationDetails,
    );
    
    print('✅ Test notification sent!');
  }

  // Get list of pending notifications
  Future<void> printPendingNotifications() async {
    final pending = await _notifications.pendingNotificationRequests();
    print('📋 Pending notifications: ${pending.length}');
    for (var notification in pending) {
      print('   ID: ${notification.id}, Title: ${notification.title}, Body: ${notification.body}');
    }
  }

  // Test a notification 2 minutes from now
  Future<void> scheduleTestTaskNotification() async {
    final testTime = DateTime.now().add(const Duration(minutes: 2));
    print('🧪 Scheduling test task notification for: $testTime');
    
    await scheduleReminderAndAlarm(
      taskId: 9999,
      title: 'Test Task (2 min)',
      body: 'This is a test notification',
      alarmTime: testTime,
    );
    
    await printPendingNotifications();
  }
}
