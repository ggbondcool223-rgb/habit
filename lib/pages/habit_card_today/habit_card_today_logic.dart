import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:habit_card/components/text_field.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/db_habit_card/db_habit_card_entity.dart';
import 'package:habit_card/utils/index.dart';
import 'package:habit_card/utils/reminder_scheduler.dart';

class HabitCardTodayLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();
  final reminderScheduler = Get.find<ReminderScheduler>();

  final today = Rx<DateTime>(DateTime.now());
  final todayString = ''.obs;

  final isDateScrollExpanded = false.obs;
  final dateScrollController = ScrollController();

  final selectedDateIndex = 15.obs;

  final searchKeyword = ''.obs;

  final allTodayHabits = <Habit>[].obs;
  final pausedHabits = <Habit>[].obs;

  final habitsByTimePeriod = <String, List<Habit>>{}.obs;

  final checkInRecords = <int, CheckInRecord>{}.obs;
  final habitChallenges = <int, Challenge>{}.obs;

  final completedCount = 0.obs;
  final totalCount = 0.obs;

  final timePeriods = <String>[].obs;

  @override
  void onInit() {
    super.onInit();
    todayString.value = getDateString(today.value);
    _loadTimePeriods();
    loadTodayHabits();
  }

  Future<void> _loadTimePeriods() async {
    try {
      final contextEntities = await db.getCheckInContexts();
      if (contextEntities.isEmpty) {
        timePeriods.value = [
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
        timePeriods.value = periods;
      }
    } catch (e) {
      timePeriods.value = [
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

  Future<void> refreshTimePeriods() async {
    await _loadTimePeriods();
    _groupHabitsByTimePeriod();
  }

  @override
  void onClose() {
    dateScrollController.dispose();
    super.onClose();
  }

  void toggleDateScroll() {
    isDateScrollExpanded.value = !isDateScrollExpanded.value;

    if (isDateScrollExpanded.value) {
      Future.delayed(const Duration(milliseconds: 50), () {
        if (dateScrollController.hasClients) {
          final itemWidth = 46.0;
          final targetIndex = selectedDateIndex.value;
          final offset =
              (targetIndex * itemWidth) - (Get.width / 2) + (itemWidth / 2);

          dateScrollController.jumpTo(offset.clamp(0.0, double.infinity));
        }
      });
    }
  }

  void selectDate(int index) {
    selectedDateIndex.value = index;

    final offset = index - 15;
    today.value = DateTime.now().add(Duration(days: offset));
    todayString.value = getDateString(today.value);

    loadTodayHabits();
  }

  Future<void> loadTodayHabits() async {
    try {
      final habits = await db.getHabits();
      final weekday = today.value.weekday;

      final todayHabits = <Habit>[];
      final paused = <Habit>[];

      for (var habit in habits) {
        final repeatDays = jsonDecode(habit.repeatDays) as List;
        if (repeatDays.contains(weekday)) {
          
          if (habit.isPaused == 1) {
            
            final pauseEndDate = DateTime.parse(habit.pauseEndDate!);
            if (today.value.isAfter(pauseEndDate)) {
              
              if (selectedDateIndex.value >= 15) {
                await db.resumeHabit(habit.id!);
                final updatedHabit = await db.getHabitById(habit.id!);
                if (updatedHabit != null) {
                  todayHabits.add(updatedHabit);
                }
              } else {
                
                todayHabits.add(habit);
              }
            } else {
              paused.add(habit);
            }
          } else {
            todayHabits.add(habit);
          }
        }
      }

      allTodayHabits.value = todayHabits;
      pausedHabits.value = paused;
      totalCount.value = todayHabits.length;

      _groupHabitsByTimePeriod();

      await _loadCheckInRecords();
      await _loadChallenges();
    } catch (e) {
      errorToast('Failed to load habits: $e');
    }
  }

  Future<void> _loadChallenges() async {
    try {
      final tempChallenges = <int, Challenge>{};

      for (var habit in allTodayHabits) {
        final challenges = await db.getOngoingChallenges(habit.id!);
        if (challenges.isNotEmpty) {
          final challenge = challenges.first;

          final completedDays = await db.getCompletedDaysInChallenge(
            habitId: habit.id!,
            startDate: challenge.startDate,
            endDate: challenge.endDate,
          );

          await db.updateChallengeProgress(challenge.id!, completedDays);

          if (completedDays >= challenge.targetDays) {
            await _completeChallenge(challenge);
            
            continue;
          }
          
          else if (DateTime.now().isAfter(DateTime.parse(challenge.endDate)) &&
              completedDays < challenge.targetDays) {
            await db.updateChallengeStatus(challenge.id!, 'failed');
            
            continue;
          }

          tempChallenges[habit.id!] = challenge.copyWith(
            completedDays: completedDays,
          );
        }
      }

      habitChallenges.value = tempChallenges;
    } catch (e) {
    }
  }

  Future<void> _completeChallenge(Challenge challenge) async {
    try {
      await db.updateChallengeStatus(
        challenge.id!,
        'completed',
        completedAt: DateTime.now().toIso8601String(),
      );

      final badge = await db.getBadgeByDays(challenge.targetDays);
      if (badge != null) {
        await db.awardBadge(challenge.id!, badge.id!);
      }

      successToast('🎉 Challenge completed! You are amazing!');
    } catch (e) {
    }
  }

  void _groupHabitsByTimePeriod() {
    habitsByTimePeriod.clear();

    for (var habit in allTodayHabits) {
      final periods = jsonDecode(habit.timePeriods) as List<dynamic>;
      for (var period in periods) {
        final periodStr = period.toString();
        if (!habitsByTimePeriod.containsKey(periodStr)) {
          habitsByTimePeriod[periodStr] = [];
        }
        habitsByTimePeriod[periodStr]!.add(habit);
      }
    }
  }

  Future<void> _loadCheckInRecords() async {
    try {
      final records = await db.getCheckInRecordsByDate(todayString.value);
      checkInRecords.clear();

      final todayHabitIds = allTodayHabits.map((h) => h.id!).toSet();

      int completed = 0;
      for (var record in records) {
        if (todayHabitIds.contains(record.habitId)) {
          checkInRecords[record.habitId] = record;
          if (record.status == 1) {
            completed++;
          }
        }
      }
      completedCount.value = completed;
    } catch (e) {
    }
  }

  void onSearchChanged(String keyword) {
    searchKeyword.value = keyword;
    if (keyword.isEmpty) {
      loadTodayHabits();
    } else {
      allTodayHabits.value = allTodayHabits
          .where(
            (habit) => habit.name.toLowerCase().contains(keyword.toLowerCase()),
          )
          .toList();
      _groupHabitsByTimePeriod();
    }
  }

  Future<void> quickCheckIn(Habit habit) async {
    try {
      final existingRecord = checkInRecords[habit.id];

      if (existingRecord != null) {
        final newStatus = existingRecord.status == 1 ? 0 : 1;
        final updatedRecord = existingRecord.copyWith(
          status: newStatus,
          time: TimeOfDay.now().format(Get.context!),
        );
        await db.updateCheckInRecord(updatedRecord);
        checkInRecords[habit.id!] = updatedRecord;
        checkInRecords.refresh();

        if (newStatus == 1) {
          completedCount.value++;

          await reminderScheduler.cancelReminderIfCheckedIn(
            habit.id!,
            todayString.value,
          );
        } else {
          completedCount.value--;
        }
      } else {
        final now = DateTime.now();
        final record = CheckInRecord(
          habitId: habit.id!,
          date: todayString.value,
          time:
              '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}',
          status: 1,
        );
        final recordId = await db.insertCheckInRecord(record);
        checkInRecords[habit.id!] = record.copyWith(id: recordId);
        checkInRecords.refresh();
        completedCount.value++;

        await reminderScheduler.cancelReminderIfCheckedIn(
          habit.id!,
          todayString.value,
        );
      }

      await _loadChallenges();

      await _checkAllHabitsCompleted();
    } catch (e) {
      errorToast('Check-in failed: $e');
    }
  }

  Future<void> handleHabitTap(Habit habit) async {
    final existingRecord = checkInRecords[habit.id];

    if (existingRecord == null || existingRecord.status == 0) {
      await quickCheckIn(habit);
    } else {
      await openCheckInDialog(habit);
    }
  }

  Future<void> openCheckInDialog(Habit habit) async {
    final existingRecord = checkInRecords[habit.id];

    await Get.dialog(
      _CheckInDialog(
        habit: habit,
        existingRecord: existingRecord,
        onSave: (status, note) async {
          await _saveCheckInRecord(habit, status, note);
        },
      ),
    );
  }

  Future<void> _saveCheckInRecord(Habit habit, int status, String? note) async {
    try {
      final now = DateTime.now();
      final timeStr =
          '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

      final existingRecord = checkInRecords[habit.id];

      if (existingRecord != null) {
        final updatedRecord = existingRecord.copyWith(
          status: status,
          note: note,
          time: timeStr,
        );
        await db.updateCheckInRecord(updatedRecord);
        checkInRecords[habit.id!] = updatedRecord;
      } else {
        final record = CheckInRecord(
          habitId: habit.id!,
          date: todayString.value,
          time: timeStr,
          status: status,
          note: note,
        );
        final id = await db.insertCheckInRecord(record);
        checkInRecords[habit.id!] = record.copyWith(id: id);
      }

      await _loadCheckInRecords();

      await _loadChallenges();

      successToast('Check-in saved successfully');

      await _checkAllHabitsCompleted();
    } catch (e) {
      errorToast('Failed to save check-in: $e');
    }
  }

  Future<void> _checkAllHabitsCompleted() async {
    if (completedCount.value == totalCount.value && totalCount.value > 0) {
      await _generateDailyCard();
    }
  }

  Future<void> _generateDailyCard() async {
    try {
      final existingCard = await db.getDailyCardByDate(todayString.value);
      if (existingCard != null) {
        return;
      }

      int totalDays = 0;
      for (var habit in allTodayHabits) {
        final days = await db.getConsecutiveDays(habit.id!);
        totalDays += days;
      }
      final avgDays = allTodayHabits.isEmpty
          ? 0
          : (totalDays / allTodayHabits.length).round();

      final motivations = _getMotivationalQuotes();
      final randomIndex = DateTime.now().millisecond % motivations.length;
      final selectedMotivation = motivations[randomIndex];

      final availableBackgrounds = [
        'assets/card_bg_1.jpg',
        'assets/card_bg_2.jpg',
        'assets/card_bg_3.jpg',
        'assets/card_bg_4.webp',
        'assets/card_bg_5.jpg',
        'assets/card_bg_6.jpg',
        'assets/card_bg_7.jpg',
        'assets/card_bg_8.webp',
        'assets/card_bg_9.webp',
        'assets/card_bg_10.jpg',
      ];
      final randomBg =
          availableBackgrounds[Random().nextInt(availableBackgrounds.length)];

      final card = DailyCard(
        date: todayString.value,
        backgroundImageUrl: randomBg,
        persistenceDays: avgDays,
        completedHabits: completedCount.value,
        uncompletedHabits: 0,
        motivationEn: selectedMotivation['en']!,
        author: selectedMotivation['author'],
        createdAt: DateTime.now().toIso8601String(),
      );

      await db.insertDailyCard(card);

      _showUnlockDialog();
    } catch (e) {
    }
  }

  List<Map<String, String>> _getMotivationalQuotes() {
    return [
      {
        'en': 'The secret of getting ahead is getting started.',
        'author': 'Mark Twain',
      },
      {
        'en':
            'Success is the sum of small efforts repeated day in and day out.',
        'author': 'Robert Collier',
      },
      {
        'en': 'Don\'t watch the clock; do what it does. Keep going.',
        'author': 'Sam Levenson',
      },
      {
        'en': 'The only way to do great work is to love what you do.',
        'author': 'Steve Jobs',
      },
      {
        'en': 'Believe you can and you\'re halfway there.',
        'author': 'Theodore Roosevelt',
      },
    ];
  }

  Future<int> getConsecutiveDays(int habitId) async {
    try {
      return await db.getConsecutiveDays(habitId);
    } catch (e) {
      return 0;
    }
  }

  @override
  Future<void> refresh() async {
    await loadTodayHabits();
  }

  void _showUnlockDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          padding: EdgeInsets.all(24.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80.w,
                height: 80.w,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.card_giftcard,
                  size: 40.sp,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 20.h),

              Text(
                'Congratulations!',
                style: TextStyle(
                  fontSize: 24.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 12.h),

              Text(
                'Daily card unlocked!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16.sp,
                  color: Colors.white.withOpacity(0.9),
                  height: 1.5,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'View it in the Daily Card page.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
              SizedBox(height: 24.h),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        Get.back();
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        side: const BorderSide(color: Colors.white, width: 1.5),
                      ),
                      child: Text(
                        'Close',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.w),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        Get.toNamed(
                          '/habit_card_daily_card',
                          arguments: {'fromToday': today.value},
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF667EEA),
                        padding: EdgeInsets.symmetric(vertical: 14.h),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        'View Card',
                        style: TextStyle(
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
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
      barrierDismissible: false,
    );
  }
}

class _CheckInDialog extends StatefulWidget {
  final Habit habit;
  final CheckInRecord? existingRecord;
  final Function(int status, String? note) onSave;

  const _CheckInDialog({
    required this.habit,
    this.existingRecord,
    required this.onSave,
  });

  @override
  State<_CheckInDialog> createState() => _CheckInDialogState();
}

class _CheckInDialogState extends State<_CheckInDialog> {
  late int selectedStatus;
  late String noteText;

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.existingRecord?.status ?? 1;
    noteText = widget.existingRecord?.note ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1C1C1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    widget.habit.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white),
                  onPressed: () => Get.back(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => selectedStatus = 1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selectedStatus == 1
                            ? const Color(0xFF13ec37).withOpacity(0.2)
                            : Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selectedStatus == 1
                              ? const Color(0xFF13ec37)
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle,
                            color: selectedStatus == 1
                                ? const Color(0xFF13ec37)
                                : Colors.white.withOpacity(0.5),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Completed',
                            style: TextStyle(
                              color: selectedStatus == 1
                                  ? const Color(0xFF13ec37)
                                  : Colors.white.withOpacity(0.5),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () => setState(() => selectedStatus = 0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selectedStatus == 0
                            ? Colors.red.withOpacity(0.2)
                            : Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selectedStatus == 0
                              ? Colors.red
                              : Colors.transparent,
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.cancel,
                            color: selectedStatus == 0
                                ? Colors.red
                                : Colors.white.withOpacity(0.5),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Incomplete',
                            style: TextStyle(
                              color: selectedStatus == 0
                                  ? Colors.red
                                  : Colors.white.withOpacity(0.5),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Note',
              style: TextStyle(
                color: Colors.white.withOpacity(0.8),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 8),
            MyTextField(
              value: noteText,
              onChange: (value) => setState(() => noteText = value),
              textStyle: const TextStyle(color: Colors.white),
              minLines: 3,
              maxLines: 3,
              hintText: 'Add a note...',
              bgColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  widget.onSave(
                    selectedStatus,
                    noteText.isEmpty ? null : noteText,
                  );
                  Get.back();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF13ec37),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Save',
                  style: TextStyle(
                    color: Color(0xFF102213),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
