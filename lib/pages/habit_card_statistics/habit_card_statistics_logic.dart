import 'package:get/get.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/db_habit_card/db_habit_card_entity.dart';
import 'package:habit_card/utils/index.dart';
import 'package:habit_card/utils/report_generator.dart';
import 'package:flutter/material.dart';

class HabitCardStatisticsLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();

  final viewMode = 'weekly'.obs;

  final currentDate = DateTime.now().obs;

  final allHabits = <Habit>[].obs;

  final dateRangeText = ''.obs;

  final habitCheckInMap = <int, List<bool>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    try {
      allHabits.value = await db.getHabits();

      _updateDateRangeText();

      await _loadCheckInRecords();
    } catch (e) {
      errorToast('Failed to load statistics: $e');
    }
  }

  Future<void> toggleViewMode(String mode) async {
    viewMode.value = mode;
    _updateDateRangeText();
    await _loadCheckInRecords();
  }

  Future<void> previousPeriod() async {
    if (viewMode.value == 'weekly') {
      currentDate.value = currentDate.value.subtract(const Duration(days: 7));
    } else {
      currentDate.value = DateTime(
        currentDate.value.year,
        currentDate.value.month - 1,
        1,
      );
    }
    _updateDateRangeText();
    await _loadCheckInRecords();
  }

  Future<void> nextPeriod() async {
    if (viewMode.value == 'weekly') {
      currentDate.value = currentDate.value.add(const Duration(days: 7));
    } else {
      currentDate.value = DateTime(
        currentDate.value.year,
        currentDate.value.month + 1,
        1,
      );
    }
    _updateDateRangeText();
    await _loadCheckInRecords();
  }

  void _updateDateRangeText() {
    if (viewMode.value == 'weekly') {
      final weekday = currentDate.value.weekday;
      final startOfWeek = currentDate.value.subtract(
        Duration(days: weekday - 1),
      );
      final endOfWeek = startOfWeek.add(const Duration(days: 6));

      dateRangeText.value =
          '${getDateString(startOfWeek).substring(5)} to ${getDateString(endOfWeek).substring(5)}';
    } else {
      final year = currentDate.value.year;
      final month = currentDate.value.month;
      final monthNames = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      dateRangeText.value = '${monthNames[month - 1]} $year';
    }
  }

  Future<void> _loadCheckInRecords() async {
    final tempMap = <int, List<bool>>{};

    if (viewMode.value == 'weekly') {
      final weekday = currentDate.value.weekday;
      final startOfWeek = currentDate.value.subtract(
        Duration(days: weekday - 1),
      );

      for (var habit in allHabits) {
        final checkIns = <bool>[];
        for (int i = 0; i < 7; i++) {
          final date = startOfWeek.add(Duration(days: i));
          final dateStr = getDateString(date);
          final record = await db.getCheckInRecord(habit.id!, dateStr);
          checkIns.add(record != null && record.status == 1);
        }
        tempMap[habit.id!] = checkIns;
      }
    } else {
      final year = currentDate.value.year;
      final month = currentDate.value.month;
      final daysInMonth = DateTime(year, month + 1, 0).day;

      for (var habit in allHabits) {
        final checkIns = <bool>[];
        for (int i = 1; i <= daysInMonth; i++) {
          final date = DateTime(year, month, i);
          final dateStr = getDateString(date);
          final record = await db.getCheckInRecord(habit.id!, dateStr);
          checkIns.add(record != null && record.status == 1);
        }
        tempMap[habit.id!] = checkIns;
      }
    }

    habitCheckInMap.clear();
    habitCheckInMap.addAll(tempMap);
  }

  List<bool> getHabitCheckIns(int habitId) {
    return habitCheckInMap[habitId] ?? [];
  }

  Future<void> exportReport() async {
    try {
      final reportGenerator = ReportGenerator();

      DateTime startDate;
      DateTime endDate;

      if (viewMode.value == 'weekly') {
        final weekday = currentDate.value.weekday;
        startDate = currentDate.value.subtract(Duration(days: weekday - 1));
        endDate = startDate.add(const Duration(days: 6));
      } else {
        final year = currentDate.value.year;
        final month = currentDate.value.month;
        final daysInMonth = DateTime(year, month + 1, 0).day;
        startDate = DateTime(year, month, 1);
        endDate = DateTime(year, month, daysInMonth);
      }

      Get.dialog(
        const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF13ec37)),
          ),
        ),
        barrierDismissible: false,
      );

      final filePath = await reportGenerator.generateWeeklyImageReport(
        startDate: startDate,
        endDate: endDate,
      );

      Get.back(); 

      if (filePath != null) {
        successToast('Report saved to gallery! 📊');
      } else {
        errorToast('Failed to save report');
      }
    } catch (e) {
      if (Get.isDialogOpen ?? false) {
        Get.back(); 
      }
      
      String errorMessage = 'Export failed';
      if (e.toString().contains('Permission denied')) {
        errorMessage = 'Permission denied. Please allow photo library access';
      } else if (e.toString().contains('Failed to save')) {
        errorMessage = 'Failed to save. Check permissions in Settings';
      }
      errorToast(errorMessage);
    }
  }
}
