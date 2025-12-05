import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../db_habit_card/db_habit_card_entity.dart';
import '../db_habit_card/data.dart';
import '../utils/index.dart';

class ChallengeDialog extends StatefulWidget {
  final Habit habit;
  final VoidCallback? onChallengeCreated;

  const ChallengeDialog({
    super.key,
    required this.habit,
    this.onChallengeCreated,
  });

  @override
  State<ChallengeDialog> createState() => _ChallengeDialogState();
}

class _ChallengeDialogState extends State<ChallengeDialog> {
  final db = Get.find<HabitCardDatabase>();
  String selectedType = '7days';
  int customDays = 7;
  bool isLoading = false;

  final Map<String, int> challengeTypes = {
    '7days': 7,
    '21days': 21,
    '30days': 30,
    '100days': 100,
  };

  Future<void> _createChallenge() async {
    setState(() {
      isLoading = true;
    });

    try {
      final now = DateTime.now();
      final targetDays = selectedType == 'custom'
          ? customDays
          : challengeTypes[selectedType]!;

      final repeatDays = jsonDecode(widget.habit.repeatDays) as List;
      final endDate = _calculateEndDate(now, targetDays, repeatDays);

      final challenge = Challenge(
        habitId: widget.habit.id!,
        challengeType: selectedType,
        targetDays: targetDays,
        startDate: getDateString(now),
        endDate: getDateString(endDate),
        status: 'ongoing',
        completedDays: 0,
        createdAt: now.toIso8601String(),
      );

      await db.insertChallenge(challenge);

      if (mounted) {
        Get.back();
        successToast('Challenge started! Good luck! 💪');
        widget.onChallengeCreated?.call();
      }
    } catch (e) {
      if (mounted) {
        errorToast('Failed to create challenge');
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  DateTime _calculateEndDate(DateTime startDate, int targetDays, List repeatDays) {
    if (repeatDays.length == 7) {
      
      return startDate.add(Duration(days: targetDays - 1));
    }

    int checkInOpportunities = 0;
    DateTime currentDate = startDate;
    
    while (checkInOpportunities < targetDays) {
      if (repeatDays.contains(currentDate.weekday)) {
        checkInOpportunities++;
      }
      if (checkInOpportunities < targetDays) {
        currentDate = currentDate.add(const Duration(days: 1));
      }
    }
    
    return currentDate;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF1E1E1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            
            Row(
              children: [
                const Text('⚡', style: TextStyle(fontSize: 24)),
                SizedBox(width: 8.w),
                Text(
                  'Start Challenge',
                  style: TextStyle(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20.h),

            _buildChallengeOption(
              '7 Days Starter',
              '7days',
              '🌱',
              'Build the foundation',
            ),
            SizedBox(height: 12.h),
            _buildChallengeOption(
              '21 Days Committed',
              '21days',
              '💪',
              'Form a solid habit',
            ),
            SizedBox(height: 12.h),
            _buildChallengeOption(
              '30 Days Master',
              '30days',
              '🏆',
              'Master your habit',
            ),
            SizedBox(height: 12.h),
            _buildChallengeOption(
              '100 Days Legend',
              '100days',
              '👑',
              'Become a legend',
            ),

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
                  const Icon(Icons.info_outline, color: Colors.green, size: 16),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      'Your streak will be preserved during the challenge',
                      style: TextStyle(fontSize: 12.sp, color: Colors.green),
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
                    onPressed: isLoading ? null : () => Get.back(),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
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
                    onPressed: isLoading ? null : _createChallenge,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    child: isLoading
                        ? SizedBox(
                            width: 20.w,
                            height: 20.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            'Start',
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChallengeOption(
    String title,
    String type,
    String emoji,
    String subtitle,
  ) {
    final isSelected = selectedType == type;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedType = type;
        });
      },
      child: Container(
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isSelected
              ? Colors.green.withOpacity(0.2)
              : Colors.grey.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            
            Container(
              width: 20.w,
              height: 20.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected ? Colors.green : Colors.grey,
                  width: 2,
                ),
                color: isSelected ? Colors.green : Colors.transparent,
              ),
              child: isSelected
                  ? Icon(Icons.check, size: 14.sp, color: Colors.white)
                  : null,
            ),
            SizedBox(width: 12.w),
            
            Text(emoji, style: const TextStyle(fontSize: 24)),
            SizedBox(width: 12.w),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12.sp, color: Colors.grey),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
