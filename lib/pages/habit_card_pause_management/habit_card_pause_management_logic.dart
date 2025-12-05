import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_habit_card/data.dart';
import '../../db_habit_card/db_habit_card_entity.dart';
import '../../utils/index.dart';

class HabitCardPauseManagementLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();

  final isLoading = false.obs;
  final pausedHabits = <Habit>[].obs;
  final pauseHistory = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;

      final allHabits = await db.getHabits();

      final paused = <Habit>[];
      final history = <Map<String, dynamic>>[];

      for (var habit in allHabits) {
        if (habit.isPaused == 1) {
          
          final pauseEndDate = DateTime.parse(habit.pauseEndDate!);
          if (DateTime.now().isAfter(pauseEndDate)) {
            
            await db.resumeHabit(habit.id!);
          } else {
            paused.add(habit);
          }
        }

        final pauses = await db.getHabitPauses(habit.id!);
        for (var pause in pauses) {
          history.add({
            'habit': habit,
            'pause': pause,
          });
        }
      }

      pausedHabits.value = paused;
      pauseHistory.value = history;
    } catch (e) {
      errorToast('Failed to load data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void showAddPauseDialog() async {
    try {
      
      final allHabits = await db.getHabits();
      final activeHabits = allHabits.where((h) => h.isPaused == 0).toList();

      if (activeHabits.isEmpty) {
        errorToast('No active habits to pause');
        return;
      }

      final selectedHabit = await Get.dialog<Habit>(
        AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text(
            'Select Habit to Pause',
            style: TextStyle(color: Colors.white),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: activeHabits.length,
              itemBuilder: (context, index) {
                final habit = activeHabits[index];
                return ListTile(
                  leading: Icon(
                    getHabitIcon(habit.icon),
                    color: const Color(0xFF13ec37),
                  ),
                  title: Text(
                    habit.name,
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () => Get.back(result: habit),
                );
              },
            ),
          ),
        ),
      );

      if (selectedHabit != null) {
        _showPauseConfigDialog(selectedHabit);
      }
    } catch (e) {
      errorToast('Failed to show dialog: $e');
    }
  }

  void _showPauseConfigDialog(Habit habit) {
    final selectedDays = 7.obs;
    final selectedReason = 'Traveling'.obs;
    final reasons = ['Sick', 'Traveling', 'Busy', 'Vacation', 'Other'];

    Get.dialog(
      Dialog(
        backgroundColor: const Color(0xFF1E1E1E),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Container(
          padding: EdgeInsets.all(20.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Text('⏸', style: TextStyle(fontSize: 24)),
                  SizedBox(width: 8.w),
                  Text(
                    'Pause ${habit.name}',
                    style: TextStyle(
                      fontSize: 20.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              Text(
                'Reason (optional)',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: 8.h),
              Obx(() => Wrap(
                    spacing: 8.w,
                    children: reasons.map((reason) {
                      final isSelected = selectedReason.value == reason;
                      return GestureDetector(
                        onTap: () => selectedReason.value = reason,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 12.w,
                            vertical: 6.h,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.yellow.withOpacity(0.2)
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.yellow
                                  : Colors.grey.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            reason,
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: isSelected ? Colors.yellow : Colors.grey,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  )),
              SizedBox(height: 20.h),
              Text(
                'Pause Duration',
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: 8.h),
              Obx(() => Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [3, 7, 14, 30].map((days) {
                      final isSelected = selectedDays.value == days;
                      return GestureDetector(
                        onTap: () => selectedDays.value = days,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 16.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Colors.yellow.withOpacity(0.2)
                                : Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8.r),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.yellow
                                  : Colors.grey.withOpacity(0.3),
                              width: 2,
                            ),
                          ),
                          child: Column(
                            children: [
                              Text(
                                '$days',
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      isSelected ? Colors.yellow : Colors.grey,
                                ),
                              ),
                              Text(
                                'days',
                                style: TextStyle(
                                  fontSize: 10.sp,
                                  color:
                                      isSelected ? Colors.yellow : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  )),
              SizedBox(height: 20.h),
              Container(
                padding: EdgeInsets.all(12.w),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8.r),
                  border: Border.all(color: Colors.green.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline,
                        color: Colors.green, size: 16),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        'Your streak will be preserved during the pause',
                        style: TextStyle(
                          fontSize: 12.sp,
                          color: Colors.green,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Get.back(),
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: Text(
                        'Cancel',
                        style: TextStyle(fontSize: 14.sp, color: Colors.grey),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () async {
                        final now = DateTime.now();
                        final endDate =
                            now.add(Duration(days: selectedDays.value));
                        await db.pauseHabit(
                          habitId: habit.id!,
                          startDate: getDateString(now),
                          endDate: getDateString(endDate),
                          reason: selectedReason.value,
                        );
                        Get.back();
                        successToast('Habit paused successfully');
                        loadData();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.yellow.shade700,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                      ),
                      child: Text(
                        'Pause',
                        style: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> resumeHabit(Habit habit) async {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Resume Habit',
          style: TextStyle(color: Colors.white),
        ),
        content: Text(
          'Resume ${habit.name} now?',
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
              try {
                await db.resumeHabit(habit.id!);
                successToast('Habit resumed! Welcome back! 💪');
                loadData();
              } catch (e) {
                errorToast('Failed to resume habit: $e');
              }
            },
            child: const Text('Resume', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }

  Future<void> extendPause(Habit habit) async {
    try {
      final newEndDate = DateTime.parse(habit.pauseEndDate!)
          .add(const Duration(days: 7));
      await db.extendPause(habit.id!, getDateString(newEndDate));
      successToast('Pause extended by 7 days');
      loadData();
    } catch (e) {
      errorToast('Failed to extend pause: $e');
    }
  }
}

