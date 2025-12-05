import 'dart:convert';
import 'package:get/get.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/db_habit_card/db_habit_card_entity.dart';
import 'package:habit_card/utils/notification_manager.dart';
import 'package:timezone/timezone.dart' as tz;

class ReminderScheduler extends GetxService {
  final HabitCardDatabase _db = Get.find<HabitCardDatabase>();
  final NotificationManager _notificationManager = NotificationManager();

  Future<void> scheduleAllReminders() async {
    try {
      
      await _notificationManager.cancelAllNotifications();

      final masterEnabled = await _db.getBoolSetting(
        'master_reminder_enabled',
        defaultValue: true,
      );
      if (!masterEnabled) {
        return;
      }

      final now = DateTime.now();
      final todayWeekday = now.weekday; 
      final todayString = _getDateString(now);

      final allContexts = await _db.getCheckInContexts();
      final enabledContexts = allContexts
          .where((c) => c.isEnabled == 1)
          .toList();

      final allHabits = await _db.getHabits();

      final todayRecords = await _db.getCheckInRecordsByDate(todayString);

      int totalNotifications = 0;

      for (final context in enabledContexts) {
        
        if (context.reminderTime == null || context.reminderTime!.isEmpty) {
          continue;
        }

        final linkedHabits = _getHabitsForContext(context, allHabits);

        if (linkedHabits.isEmpty) {
          continue;
        }

        final activeDays = _getActiveDaysForHabits(linkedHabits);
        if (!activeDays.contains(todayWeekday)) {
          continue;
        }

        final hasUncompleted = _hasUncompletedHabits(
          linkedHabits,
          todayRecords,
        );

        if (!hasUncompleted) {
          continue;
        }

        final timeParts = context.reminderTime!.split(':');
        if (timeParts.length != 2) {
          continue;
        }

        final hour = int.tryParse(timeParts[0]);
        final minute = int.tryParse(timeParts[1]);

        if (hour == null || minute == null) {
          continue;
        }

        final notificationTime = DateTime(
          now.year,
          now.month,
          now.day,
          hour,
          minute,
        );

        if (notificationTime.isBefore(now)) {
          continue;
        }

        final notificationId = _getTodayNotificationId(context.id!);
        final scheduledDate = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day,
          hour,
          minute,
        );

        await _notificationManager.scheduleNotification(
          id: notificationId,
          title: context.notificationTitle ?? 'Time to Check In',
          body: context.notificationBody ?? 'Don\'t forget your habits!',
          scheduledDate: scheduledDate,
        );

        totalNotifications++;
      }

    } catch (e) {
    }
  }

  Future<void> scheduleHabitReminder(Habit habit) async {
    
    return;
  }

  Future<void> cancelHabitReminder(int habitId) async {
    
    return;
  }

  Future<void> cancelReminderIfCheckedIn(int habitId, String date) async {
    try {
      
      final habit = await _db.getHabitById(habitId);
      if (habit == null) return;

      final timePeriods = jsonDecode(habit.timePeriods) as List<dynamic>;

      final allContexts = await _db.getCheckInContexts();

      final allHabits = await _db.getHabits();

      final todayRecords = await _db.getCheckInRecordsByDate(date);

      for (final contextName in timePeriods) {
        final context = allContexts.firstWhere(
          (c) => c.name == contextName.toString(),
          orElse: () => const CheckInContext(name: '', createdAt: ''),
        );

        if (context.id == null) continue;

        final linkedHabits = _getHabitsForContext(context, allHabits);

        final hasUncompleted = _hasUncompletedHabits(
          linkedHabits,
          todayRecords,
        );

        if (!hasUncompleted) {
          
          final notificationId = _getTodayNotificationId(context.id!);
          await _notificationManager.cancelNotification(notificationId);
        }
      }
    } catch (e) {
    }
  }

  int _getTodayNotificationId(int contextId) {
    return contextId;
  }

  List<Habit> _getHabitsForContext(
    CheckInContext context,
    List<Habit> allHabits,
  ) {
    final linkedHabits = <Habit>[];

    for (final habit in allHabits) {
      try {
        final timePeriods = jsonDecode(habit.timePeriods) as List<dynamic>;
        final containsContext = timePeriods.any(
          (tp) => tp.toString() == context.name,
        );

        if (containsContext) {
          linkedHabits.add(habit);
        }
      } catch (e) {
        continue;
      }
    }

    return linkedHabits;
  }

  Set<int> _getActiveDaysForHabits(List<Habit> habits) {
    final activeDays = <int>{};

    for (final habit in habits) {
      try {
        final repeatDays = jsonDecode(habit.repeatDays) as List<dynamic>;
        for (final day in repeatDays) {
          if (day is int && day >= 1 && day <= 7) {
            activeDays.add(day);
          }
        }
      } catch (e) {
        continue;
      }
    }

    return activeDays;
  }

  bool _hasUncompletedHabits(
    List<Habit> habits,
    List<CheckInRecord> todayRecords,
  ) {
    for (final habit in habits) {
      final record = todayRecords.firstWhere(
        (r) => r.habitId == habit.id,
        orElse: () =>
            const CheckInRecord(habitId: -1, date: '', time: '', status: 0),
      );

      if (record.habitId == -1 || record.status != 1) {
        return true;
      }
    }

    return false;
  }

  String _getDateString(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  String _getDayName(int weekday) {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return days[weekday - 1];
  }
}
