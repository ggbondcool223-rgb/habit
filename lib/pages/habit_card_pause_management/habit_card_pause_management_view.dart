import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../db_habit_card/db_habit_card_entity.dart';
import '../../utils/index.dart';
import 'habit_card_pause_management_logic.dart';

class HabitCardPauseManagementView
    extends GetView<HabitCardPauseManagementLogic> {
  const HabitCardPauseManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Pause Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: controller.showAddPauseDialog,
          ),
        ],
      ),
      body: Obx(
        () => controller.isLoading.value
            ? const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF13ec37)),
                ),
              )
            : RefreshIndicator(
                onRefresh: controller.loadData,
                backgroundColor: const Color(0xFF1C1C1E),
                color: const Color(0xFF13ec37),
                child: controller.pausedHabits.isEmpty &&
                        controller.pauseHistory.isEmpty
                    ? _buildEmptyState()
                    : ListView(
                        padding: EdgeInsets.all(16.w),
                        children: [
                          if (controller.pausedHabits.isNotEmpty) ...[
                            _buildSectionTitle('Currently Paused'),
                            SizedBox(height: 12.h),
                            ...controller.pausedHabits.map(
                              (habit) => _buildPausedHabitCard(habit),
                            ),
                            SizedBox(height: 24.h),
                          ],
                          if (controller.pauseHistory.isNotEmpty) ...[
                            _buildSectionTitle('Pause History'),
                            SizedBox(height: 12.h),
                            ...controller.pauseHistory.map(
                              (item) => _buildHistoryCard(
                                item['habit'] as Habit,
                                item['pause'] as HabitPause,
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.pause_circle_outline,
            size: 80.sp,
            color: Colors.grey,
          ),
          SizedBox(height: 16.h),
          Text(
            'No Paused Habits',
            style: TextStyle(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Tap + to pause a habit',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 16.sp,
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  Widget _buildPausedHabitCard(Habit habit) {
    final daysLeft = DateTime.parse(habit.pauseEndDate!)
        .difference(DateTime.now())
        .inDays;

    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.yellow.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.yellow.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: Colors.yellow.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Icon(
                  getHabitIcon(habit.icon),
                  color: Colors.yellow.shade700,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: TextStyle(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Paused',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.yellow.shade700,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton(
                icon: const Icon(Icons.more_vert, color: Colors.white),
                color: const Color(0xFF1E1E1E),
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'resume',
                    child: Row(
                      children: [
                        Icon(Icons.play_arrow, color: Colors.green),
                        SizedBox(width: 8),
                        Text('Resume', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'extend',
                    child: Row(
                      children: [
                        Icon(Icons.add_circle_outline, color: Colors.orange),
                        SizedBox(width: 8),
                        Text('Extend', style: TextStyle(color: Colors.white)),
                      ],
                    ),
                  ),
                ],
                onSelected: (value) {
                  if (value == 'resume') {
                    controller.resumeHabit(habit);
                  } else if (value == 'extend') {
                    controller.extendPause(habit);
                  }
                },
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Paused Until',
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      habit.pauseEndDate!,
                      style: TextStyle(
                        fontSize: 14.sp,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Days Left',
                    style: TextStyle(
                      fontSize: 12.sp,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    '$daysLeft days',
                    style: TextStyle(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.yellow.shade700,
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (habit.pauseReason != null) ...[
            SizedBox(height: 8.h),
            Text(
              'Reason: ${habit.pauseReason}',
              style: TextStyle(
                fontSize: 12.sp,
                color: Colors.grey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHistoryCard(Habit habit, HabitPause pause) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.grey.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: Colors.grey.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 40.w,
            height: 40.h,
            decoration: BoxDecoration(
              color: Colors.grey.withOpacity(0.2),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Icon(
              getHabitIcon(habit.icon),
              color: Colors.grey,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit.name,
                  style: TextStyle(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 4.h),
                Text(
                  '${pause.startDate} - ${pause.actualResumeDate ?? pause.endDate}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey,
                  ),
                ),
                if (pause.reason != null) ...[
                  SizedBox(height: 2.h),
                  Text(
                    pause.reason!,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

