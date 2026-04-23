import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:true_voice/models/plan_model.dart';
import 'package:true_voice/models/task_progress_model.dart';
import 'package:true_voice/models/user_model.dart';

class NotificationSchedulerService {
  NotificationSchedulerService._();

  static final NotificationSchedulerService instance =
      NotificationSchedulerService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    tz.initializeTimeZones();
    try {
      final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: android);
    await _plugin.initialize(initSettings);
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  Future<void> rescheduleForState({
    required UserModel user,
    required PlanModel? plan,
    required TaskProgressModel progress,
  }) async {
    if (!_initialized) {
      await initialize();
    }

    await cancelAll();

    if (!user.dailyNotifications) {
      return;
    }

    final currentWord = progress.word.trim().isNotEmpty
        ? progress.word.trim()
        : plan?.dayAt(0)?.word.trim() ?? '';
    if (currentWord.isEmpty) {
      return;
    }

    final reminderTime = _parseReminderTime(user.reminderTime);
    final wordsThisWeek = _weeklyWords(plan, progress);
    final dailyNotifications = progress.notifications.take(3).toList();

    for (var index = 0; index < dailyNotifications.length; index++) {
      final item = dailyNotifications[index];
      await _scheduleDaily(
        id: 1001 + index,
        title: item.title,
        body: item.body,
        time: _shiftTime(reminderTime, Duration(hours: index * 4)),
      );
    }
    await _scheduleWeeklySummary(words: wordsThisWeek, user: user);
  }

  List<String> _weeklyWords(PlanModel? plan, TaskProgressModel progress) {
    final words = <String>[];
    if (progress.word.trim().isNotEmpty) {
      words.add(progress.word.trim());
    }
    if (plan != null) {
      for (final day in plan.days) {
        if (!words.contains(day.word.trim())) {
          words.add(day.word.trim());
        }
      }
    }
    return words.take(7).toList();
  }

  Future<void> _scheduleWeeklySummary({
    required List<String> words,
    required UserModel user,
  }) async {
    final body = words.isEmpty
        ? 'Review your week of practice and keep the rhythm going.'
        : 'This week you learned: ${words.join(', ')}.';
    final friday = _nextDayOfWeek(
      DateTime.saturday,
      _parseReminderTime(user.reminderTime),
    );

    await _plugin.zonedSchedule(
      1004,
      'Weekly word recap',
      body,
      friday,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'true_voice_weekly',
          'Weekly recap',
          channelDescription: 'Weekly summary of words learned.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
    );
  }

  Future<void> _scheduleDaily({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime time,
  }) async {
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      time,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'true_voice_daily',
          'Daily practice reminders',
          channelDescription: 'Daily practice and encouragement reminders.',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  tz.TZDateTime _nextDayOfWeek(int weekday, tz.TZDateTime timeOfDay) {
    var scheduled = tz.TZDateTime(
      tz.local,
      timeOfDay.year,
      timeOfDay.month,
      timeOfDay.day,
      timeOfDay.hour,
      timeOfDay.minute,
      timeOfDay.second,
    );
    while (scheduled.weekday != weekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    if (scheduled.isBefore(tz.TZDateTime.now(tz.local))) {
      scheduled = scheduled.add(const Duration(days: 7));
    }
    return scheduled;
  }

  tz.TZDateTime _parseReminderTime(String value) {
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})\s*([AP]M)$',
      caseSensitive: false,
    ).firstMatch(value.trim().replaceAll('.', ''));
    final now = tz.TZDateTime.now(tz.local);
    if (match == null) {
      return tz.TZDateTime(tz.local, now.year, now.month, now.day, 8);
    }

    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final ampm = match.group(3)!.toUpperCase();
    if (ampm == 'PM' && hour != 12) {
      hour += 12;
    }
    if (ampm == 'AM' && hour == 12) {
      hour = 0;
    }

    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  tz.TZDateTime _shiftTime(tz.TZDateTime base, Duration shift) {
    final shifted = base.add(shift);
    final now = tz.TZDateTime.now(tz.local);
    return shifted.isBefore(now)
        ? shifted.add(const Duration(days: 1))
        : shifted;
  }
}
