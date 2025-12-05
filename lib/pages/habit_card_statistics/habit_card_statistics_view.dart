import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:habit_card/utils/index.dart';
import 'habit_card_statistics_logic.dart';

class HabitCardStatisticsView extends GetView<HabitCardStatisticsLogic> {
  const HabitCardStatisticsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Statistics'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download, color: Colors.white),
            onPressed: controller.exportReport,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 24.h),
            _buildSegmentedControl(),
            SizedBox(height: 12.h),
            _buildDateNavigator(),
            Expanded(child: _buildHabitList()),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedControl() {
    return Obx(
      () => Container(
        margin: EdgeInsets.symmetric(horizontal: 68.w),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => controller.toggleViewMode('weekly'),
                child: _buildSegment(
                  'Weekly',
                  controller.viewMode.value == 'weekly',
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => controller.toggleViewMode('monthly'),
                child: _buildSegment(
                  'Monthly',
                  controller.viewMode.value == 'monthly',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegment(String title, bool isSelected) {
    return Container(
      height: 36.h,
      margin: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: isSelected ? Colors.black : Colors.transparent,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Center(
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFFA1A1AA),
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildDateNavigator() {
    return Obx(
      () => Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: controller.previousPeriod,
              child: Container(
                width: 40.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chevron_left,
                  color: Colors.white,
                  size: 28.sp,
                ),
              ),
            ),
            Text(
              controller.dateRangeText.value,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            GestureDetector(
              onTap: controller.nextPeriod,
              child: Container(
                width: 40.w,
                height: 40.h,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.chevron_right,
                  color: Colors.white,
                  size: 28.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitList() {
    return Obx(() {
      if (controller.allHabits.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.bar_chart,
                size: 80.sp,
                color: const Color(0xFF3F3F46),
              ),
              SizedBox(height: 16.h),
              Text(
                'No habits found',
                style: TextStyle(
                  color: const Color(0xFFA1A1AA),
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        );
      }

      final days = controller.viewMode.value == 'weekly'
          ? ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
          : List.generate(
              controller.habitCheckInMap.values.isNotEmpty
                  ? controller.habitCheckInMap.values.first.length
                  : DateTime(
                      controller.currentDate.value.year,
                      controller.currentDate.value.month + 1,
                      0,
                    ).day,
              (i) => '${i + 1}',
            );

      return ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: controller.allHabits.length,
        itemBuilder: (context, index) {
          final habit = controller.allHabits[index];

          final checkIns = controller.habitCheckInMap[habit.id!] ?? [];

          return Container(
            margin: EdgeInsets.only(bottom: 16.h),
            padding: EdgeInsets.all(16.w),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1C1E),
              border: Border.all(color: const Color(0xFF27272A)),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      getHabitIcon(habit.icon),
                      size: 24.sp,
                      color: Colors.white,
                    ),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        habit.name,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 12.h),
                if (controller.viewMode.value == 'weekly')
                  _buildWeeklyView(days, checkIns)
                else
                  _buildMonthlyView(checkIns),
              ],
            ),
          );
        },
      );
    });
  }

  Widget _buildWeeklyView(List<String> days, List<bool> checkIns) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: List.generate(7, (dayIndex) {
        final isCompleted = dayIndex < checkIns.length && checkIns[dayIndex];
        return Column(
          children: [
            Text(
              days[dayIndex],
              style: TextStyle(
                color: const Color(0xFFA1A1AA),
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 8.h),
            Container(
              width: 24.w,
              height: 24.h,
              decoration: BoxDecoration(
                color: isCompleted
                    ? const Color(0xFF13ec37)
                    : const Color(0xFF27272A),
                shape: BoxShape.circle,
              ),
              child: isCompleted
                  ? Icon(
                      Icons.check,
                      color: const Color(0xFF102213),
                      size: 20.sp,
                    )
                  : null,
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMonthlyView(List<bool> checkIns) {
    return Wrap(
      spacing: 4.w,
      runSpacing: 4.h,
      children: List.generate(checkIns.length, (index) {
        final isCompleted = checkIns[index];
        return Container(
          width: 28.w,
          height: 28.h,
          decoration: BoxDecoration(
            color: isCompleted
                ? const Color(0xFF13ec37)
                : const Color(0xFF27272A),
            borderRadius: BorderRadius.circular(6.r),
          ),
          child: Center(
            child: Text(
              '${index + 1}',
              style: TextStyle(
                color: isCompleted
                    ? const Color(0xFF102213)
                    : const Color(0xFFA1A1AA),
                fontSize: 10.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }),
    );
  }
}
