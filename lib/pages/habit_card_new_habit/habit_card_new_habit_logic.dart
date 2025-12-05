import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/db_habit_card/db_habit_card_entity.dart';
import 'package:habit_card/utils/index.dart';
import 'package:habit_card/utils/reminder_scheduler.dart';
import 'package:habit_card/components/habit_card_challenge_dialog.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HabitCardNewHabitLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();

  final habitName = ''.obs;
  final selectedContext = ''.obs; 
  final selectedDays = <int>[1, 2, 3, 4, 5].obs; 
  final selectedIcon = 'coffee'.obs; 
  final motivation = ''.obs;

  final isEditMode = false.obs;
  Habit? editingHabit;

  final contexts = <String>[].obs;

  final iconNames = habitIconMap.keys.toList();

  final motivationalQuotes = [
    'Small steps every day lead to big changes.',
    'You are stronger than you think.',
    'Progress, not perfection.',
    'Make today count.',
    'Believe in yourself.',
    'One day at a time.',
    'You\'ve got this!',
    'Keep going, you\'re doing great.',
    'Every day is a new opportunity.',
    'Success is built one habit at a time.',
  ];

  @override
  void onInit() {
    super.onInit();
    
    _loadContexts();
    
    if (Get.arguments != null && Get.arguments is Habit) {
      isEditMode.value = true;
      editingHabit = Get.arguments as Habit;
      _loadHabitData();
    }
  }

  Future<void> _loadContexts() async {
    final contextEntities = await db.getCheckInContexts();
    if (contextEntities.isEmpty) {
      contexts.value = [
        'Anytime',
        'After waking up',
        'Morning habit',
        'Noon time',
        'Afternoon habit',
        'Evening habit',
        'Before sleep',
      ];
    } else {
      contexts.value = contextEntities.map((c) => c.name).toList();
    }
    if (contexts.isNotEmpty && selectedContext.value.isEmpty) {
      selectedContext.value = contexts.first;
    }
  }

  Future<void> refreshContexts() async {
    final oldSelectedContext = selectedContext.value;
    await _loadContexts();
    
    if (contexts.contains(oldSelectedContext)) {
      selectedContext.value = oldSelectedContext;
    } else if (contexts.isNotEmpty) {
      selectedContext.value = contexts.first;
    }
  }

  void _loadHabitData() {
    if (editingHabit == null) return;

    habitName.value = editingHabit!.name;
    selectedIcon.value = editingHabit!.icon;
    motivation.value = editingHabit!.motivation ?? '';

    try {
      final periods = jsonDecode(editingHabit!.timePeriods) as List;
      if (periods.isNotEmpty) {
        selectedContext.value = periods.first.toString();
      }
    } catch (e) {
    }

    try {
      final days = jsonDecode(editingHabit!.repeatDays) as List;
      selectedDays.value = days.map((e) => e as int).toList();
    } catch (e) {
    }
  }

  void selectContext(String context) {
    selectedContext.value = context;
  }

  void toggleDay(int day) {
    if (selectedDays.contains(day)) {
      selectedDays.remove(day);
    } else {
      selectedDays.add(day);
    }
  }

  void selectIcon(String icon) {
    selectedIcon.value = icon;
  }

  void showIconPicker() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text('Select Icon', style: TextStyle(color: Colors.white)),
        content: SizedBox(
          width: double.maxFinite,
          child: GridView.builder(
            shrinkWrap: true,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 5,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemCount: iconNames.length,
            itemBuilder: (context, index) {
              final iconName = iconNames[index];
              final iconData = getHabitIcon(iconName);
              return GestureDetector(
                onTap: () {
                  selectIcon(iconName);
                  Get.back();
                },
                child: Obx(
                  () => Container(
                    decoration: BoxDecoration(
                      color: selectedIcon.value == iconName
                          ? const Color(0xFF13ec37).withOpacity(0.3)
                          : Colors.white.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selectedIcon.value == iconName
                            ? const Color(0xFF13ec37)
                            : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Icon(iconData, size: 28, color: Colors.white),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  void generateRandomMotivation() {
    final random = Random();
    final randomQuote =
        motivationalQuotes[random.nextInt(motivationalQuotes.length)];
    motivation.value = randomQuote;
  }

  Future<void> showHabitLibraryPicker() async {
    final habitLibraryEntities = await db.getHabitLibrary();
    final habitLibrary = habitLibraryEntities
        .map((item) => {'name': item.name, 'description': item.description})
        .toList();

    if (habitLibrary.isEmpty) {
      errorToast('Habit library is empty');
      return;
    }

    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxHeight: 500),
          decoration: BoxDecoration(
            color: const Color(0xFF1C1C1E),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: const Color(0xFF13ec37).withOpacity(0.3),
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF13ec37).withOpacity(0.2),
                      const Color(0xFF13ec37).withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF13ec37).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.folder_special,
                        color: Color(0xFF13ec37),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Habit Library',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white54),
                      onPressed: () => Get.back(),
                    ),
                  ],
                ),
              ),
              
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Text(
                  'Select a preset habit to get started quickly',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.6),
                    fontSize: 14,
                  ),
                ),
              ),
              
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  itemCount: habitLibrary.length,
                  itemBuilder: (context, index) {
                    final habit = habitLibrary[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            habitName.value = habit['name'] as String;
                            Get.back();
                            successToast('Habit selected');
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF1C3220).withOpacity(0.4),
                                  const Color(0xFF1C3220).withOpacity(0.2),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF13ec37).withOpacity(0.2),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        habit['name'] as String,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      if (habit['description'] != null) ...[
                                        const SizedBox(height: 4),
                                        Text(
                                          habit['description'] as String,
                                          style: TextStyle(
                                            color: Colors.white.withOpacity(
                                              0.6,
                                            ),
                                            fontSize: 13,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: const Color(
                                    0xFF13ec37,
                                  ).withOpacity(0.6),
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  bool _validateForm() {
    if (habitName.value.trim().isEmpty) {
      errorToast('Please enter habit name');
      return false;
    }

    if (selectedContext.value.isEmpty) {
      errorToast('Please select a context');
      return false;
    }

    if (selectedDays.isEmpty) {
      errorToast('Please select at least one day');
      return false;
    }

    return true;
  }

  Future<void> saveHabit() async {
    if (!_validateForm()) return;

    try {
      
      final timePeriods = jsonEncode([selectedContext.value]);
      final repeatDays = jsonEncode(selectedDays);

      if (isEditMode.value && editingHabit != null) {
        
        final updatedHabit = editingHabit!.copyWith(
          name: habitName.value.trim(),
          icon: selectedIcon.value,
          timePeriods: timePeriods,
          repeatDays: repeatDays,
          motivation: motivation.value.trim().isEmpty
              ? null
              : motivation.value.trim(),
        );

        await db.updateHabit(updatedHabit);
        successToast('Habit updated successfully');
      } else {
        
        final habit = Habit(
          name: habitName.value.trim(),
          icon: selectedIcon.value,
          timePeriods: timePeriods,
          repeatDays: repeatDays,
          motivation: motivation.value.trim().isEmpty
              ? null
              : motivation.value.trim(),
          createdAt: DateTime.now().toIso8601String(),
        );

        await db.insertHabit(habit);
        successToast('Habit created successfully');
      }

      final reminderScheduler = Get.find<ReminderScheduler>();
      await reminderScheduler.scheduleAllReminders();

      Get.back(result: true);
    } catch (e) {
      errorToast('Failed to save habit: $e');
    }
  }

  Future<void> deleteHabit() async {
    if (editingHabit == null) return;

    try {
      await Get.dialog(
        AlertDialog(
          backgroundColor: const Color(0xFF1C1C1E),
          title: const Text(
            'Delete Habit',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'Are you sure you want to delete this habit? This action cannot be undone.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                Get.back();
                await db.deleteHabit(editingHabit!.id!);
                successToast('Habit deleted successfully');
                Get.back(result: true);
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

  void startChallenge() {
    if (editingHabit == null) return;

    Get.dialog(
      ChallengeDialog(
        habit: editingHabit!,
        onChallengeCreated: () {
          
          _loadHabitData();
        },
      ),
    );
  }

  void pauseHabit() {
    if (editingHabit == null) return;

    if (editingHabit!.isPaused == 1) {
      _showResumeDialog();
      return;
    }

    _showPauseDialog();
  }

  void _showPauseDialog() {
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
                    'Pause Habit',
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
                          habitId: editingHabit!.id!,
                          startDate: getDateString(now),
                          endDate: getDateString(endDate),
                          reason: selectedReason.value,
                        );
                        Get.back();
                        successToast('Habit paused successfully');
                        
                        editingHabit =
                            await db.getHabitById(editingHabit!.id!);
                        _loadHabitData();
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

  void _showResumeDialog() {
    final daysLeft = DateTime.parse(editingHabit!.pauseEndDate!)
        .difference(DateTime.now())
        .inDays;

    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Row(
          children: [
            const Text('⏸', style: TextStyle(fontSize: 24)),
            SizedBox(width: 8.w),
            const Text(
              'Habit Paused',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reason: ${editingHabit!.pauseReason ?? 'Not specified'}',
              style: const TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 8.h),
            Text(
              'Paused: ${editingHabit!.pauseStartDate} - ${editingHabit!.pauseEndDate}',
              style: const TextStyle(color: Colors.grey),
            ),
            SizedBox(height: 8.h),
            Text(
              'Resume in: $daysLeft days',
              style: const TextStyle(
                color: Colors.yellow,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () async {
              await db.extendPause(
                editingHabit!.id!,
                getDateString(DateTime.parse(editingHabit!.pauseEndDate!)
                    .add(const Duration(days: 7))),
              );
              Get.back();
              successToast('Pause extended by 7 days');
              editingHabit = await db.getHabitById(editingHabit!.id!);
              _loadHabitData();
            },
            child: const Text('Extend', style: TextStyle(color: Colors.orange)),
          ),
          TextButton(
            onPressed: () async {
              await db.resumeHabit(editingHabit!.id!);
              Get.back();
              successToast('Habit resumed! Welcome back! 💪');
              editingHabit = await db.getHabitById(editingHabit!.id!);
              _loadHabitData();
            },
            child:
                const Text('Resume Now', style: TextStyle(color: Colors.green)),
          ),
        ],
      ),
    );
  }
}
