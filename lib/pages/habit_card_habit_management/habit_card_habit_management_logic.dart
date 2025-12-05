import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/db_habit_card/db_habit_card_entity.dart';
import 'package:habit_card/utils/index.dart';
import 'package:habit_card/utils/reminder_scheduler.dart';

class HabitCardHabitManagementLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();

  final allHabits = <Habit>[].obs;

  final filteredHabits = <Habit>[].obs;

  final searchKeyword = ''.obs;

  final selectedFilter = 'All'.obs;

  final filterOptions = <String>[].obs;

  final habitStreaks = <int, int>{}.obs;

  @override
  void onInit() {
    super.onInit();
    _loadFilterOptions();
    loadHabits();
  }

  Future<void> _loadFilterOptions() async {
    try {
      final contextEntities = await db.getCheckInContexts();
      if (contextEntities.isEmpty) {
        filterOptions.value = [
          'All',
          'Anytime',
          'After waking up',
          'Morning habit',
          'Noon time',
          'Afternoon habit',
          'Evening habit',
          'Before sleep',
        ];
      } else {
        final periods = contextEntities.map((c) => c.name).toList();
        filterOptions.value = ['All', ...periods];
      }
    } catch (e) {
      
      filterOptions.value = [
        'All',
        'Anytime',
        'After waking up',
        'Morning habit',
        'Noon time',
        'Afternoon habit',
        'Evening habit',
        'Before sleep',
      ];
    }
  }

  Future<void> refreshFilterOptions() async {
    await _loadFilterOptions();
    selectedFilter.value = 'All';
    _applyFilter();
  }

  Future<void> loadHabits() async {
    try {
      final habits = await db.getHabits();
      allHabits.value = habits;

      for (var habit in habits) {
        final streak = await db.getConsecutiveDays(habit.id!);
        habitStreaks[habit.id!] = streak;
      }

      _applyFilter();
    } catch (e) {
      errorToast('Failed to load habits: $e');
    }
  }

  void _applyFilter() {
    if (selectedFilter.value == 'All') {
      filteredHabits.value = List.from(allHabits);
    } else {
      filteredHabits.value = allHabits.where((habit) {
        try {
          final periods = jsonDecode(habit.timePeriods) as List;
          return periods.contains(selectedFilter.value);
        } catch (e) {
          return false;
        }
      }).toList();
    }
  }

  void selectFilter(String filter) {
    selectedFilter.value = filter;
    _applyFilter();
  }

  void onSearchChanged(String keyword) {
    searchKeyword.value = keyword;
    if (keyword.isEmpty) {
      
      selectedFilter.value = 'All';
      _applyFilter();
    } else {
      filteredHabits.value = allHabits
          .where(
            (habit) => habit.name.toLowerCase().contains(keyword.toLowerCase()),
          )
          .toList();
    }
  }

  int getStreak(int habitId) {
    return habitStreaks[habitId] ?? 0;
  }

  @override
  Future<void> refresh() async {
    await loadHabits();
  }

  Future<void> deleteHabit(Habit habit) async {
    try {
      await Get.dialog(
        AlertDialog(
          backgroundColor: const Color(0xFF1C1C1E),
          title: const Text(
            'Delete Habit',
            style: TextStyle(color: Colors.white),
          ),
          content: Text(
            'Are you sure you want to delete "${habit.name}"? This action cannot be undone.',
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Get.back();
                await db.deleteHabit(habit.id!);
                successToast('Habit deleted successfully');
                await loadHabits();

                final reminderScheduler = Get.find<ReminderScheduler>();
                await reminderScheduler.scheduleAllReminders();
              },
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
    } catch (e) {
      errorToast('Failed to delete habit: $e');
    }
  }
}
