import 'package:get/get.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/utils/index.dart';
import 'package:intl/intl.dart';

class HabitCardHabitCalendarLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();

  final currentMonth = DateTime.now().obs;

  final monthTitle = ''.obs;

  final markedDates = <int>[].obs;

  final checkInLogs = <Map<String, dynamic>>[].obs;

  final totalStreakDays = 0.obs; 
  final currentConsecutiveDays = 0.obs; 

  final selectedDay = Rxn<int>();

  int get daysInMonth {
    return DateTime(
      currentMonth.value.year,
      currentMonth.value.month + 1,
      0,
    ).day;
  }

  int get firstWeekdayOfMonth {
    return DateTime(
          currentMonth.value.year,
          currentMonth.value.month,
          1,
        ).weekday %
        7;
  }

  @override
  void onInit() {
    super.onInit();
    _updateMonthTitle();
    loadMonthData();
    selectedDay.value = DateTime.now().day;
    selectDay(selectedDay.value!);
  }

  void _updateMonthTitle() {
    monthTitle.value = DateFormat('MMMM yyyy').format(currentMonth.value);
  }

  Future<void> loadMonthData() async {
    try {
      final year = currentMonth.value.year;
      final month = currentMonth.value.month;

      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 0);

      final startDateStr = getDateString(startDate);
      final endDateStr = getDateString(endDate);

      final records = await db.getCheckInRecordsByDateRange(
        startDateStr,
        endDateStr,
      );

      final marked = <int>{};

      for (var record in records) {
        if (record.status == 1) {
          
          final date = DateTime.parse(record.date);
          marked.add(date.day);
        }
      }

      markedDates.value = marked.toList()..sort();

      await _calculateMonthlyStats();
    } catch (e) {
      errorToast('Failed to load calendar data: $e');
    }
  }

  Future<void> _calculateMonthlyStats() async {
    try {
      final year = currentMonth.value.year;
      final month = currentMonth.value.month;

      final startDate = DateTime(year, month, 1);
      final endDate = DateTime(year, month + 1, 0);

      final startDateStr = getDateString(startDate);
      final endDateStr = getDateString(endDate);

      final records = await db.getCheckInRecordsByDateRange(
        startDateStr,
        endDateStr,
      );

      final completedRecords = records.where((r) => r.status == 1).toList();

      final uniqueDates = <String>{};
      for (var record in completedRecords) {
        uniqueDates.add(record.date);
      }

      totalStreakDays.value = uniqueDates.length;

      int consecutiveDays = 0;
      final today = DateTime.now();

      for (int i = 0; i <= daysInMonth; i++) {
        final checkDate = DateTime(year, month, today.day - i);

        if (checkDate.month != month || checkDate.year != year) {
          break;
        }

        final dateStr = getDateString(checkDate);

        if (uniqueDates.contains(dateStr)) {
          consecutiveDays++;
        } else {
          
          break;
        }
      }

      currentConsecutiveDays.value = consecutiveDays;
    } catch (e) {
    }
  }

  void previousMonth() {
    currentMonth.value = DateTime(
      currentMonth.value.year,
      currentMonth.value.month - 1,
      1,
    );
    selectedDay.value = 0;
    checkInLogs.value = [];
    _updateMonthTitle();
    loadMonthData();
  }

  void nextMonth() {
    currentMonth.value = DateTime(
      currentMonth.value.year,
      currentMonth.value.month + 1,
      1,
    );
    selectedDay.value = 0;
    checkInLogs.value = [];
    _updateMonthTitle();
    loadMonthData();
  }

  bool isDayMarked(int day) {
    return markedDates.contains(day);
  }

  bool isToday(int day) {
    final now = DateTime.now();
    return now.year == currentMonth.value.year &&
        now.month == currentMonth.value.month &&
        now.day == day;
  }

  String formatLogDate(String dateStr, String timeStr) {
    try {
      final date = DateTime.parse(dateStr);
      final monthName = DateFormat('MMM').format(date);
      final dayName = DateFormat('EEE').format(date);
      return '$monthName ${date.day}, $dayName $timeStr';
    } catch (e) {
      return dateStr;
    }
  }

  void selectDay(int day) async {
    selectedDay.value = day; 

    final records = await db.getCheckInRecordsByDate(
      getDateString(
        DateTime(currentMonth.value.year, currentMonth.value.month, day),
      ),
    );

    final logsWithHabitName = await Future.wait(
      records.reversed.map((record) async {
        final habit = await db.getHabitById(record.habitId);
        final logMap = record.toMap();
        logMap['habit_name'] = habit?.name ?? 'Unknown';
        logMap['habit_icon'] = habit?.icon ?? '';
        return logMap;
      }),
    );

    checkInLogs.value = logsWithHabitName;
  }
}
