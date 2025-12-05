import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:habit_card/components/habit_card_calendar.dart';
import 'package:habit_card/utils/index.dart';
import 'habit_card_habit_calendar_logic.dart';

class HabitCardHabitCalendarView extends GetView<HabitCardHabitCalendarLogic> {
  const HabitCardHabitCalendarView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Habit Calendar')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 4.h),
              _buildCalendar(),
              SizedBox(height: 8.h),
              _buildCheckInLog(),
              SizedBox(height: 8.h),
              _buildMonthlyStatistics(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar() {
    return Obx(
      () => HabitCardCalendar(
        monthTitle: controller.monthTitle.value,
        daysInMonth: controller.daysInMonth,
        firstWeekdayOfMonth: controller.firstWeekdayOfMonth,
        markedDates: controller.markedDates.value,
        onPreviousMonth: controller.previousMonth,
        onNextMonth: controller.nextMonth,
        isToday: controller.isToday,
        selectedDay: controller.selectedDay.value,
        onDaySelected: controller.selectDay,
      ),
    );
  }

  Widget _buildCheckInLog() {
    return Obx(
      () => Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              title: 'Check-in Log',
              subtitle: '${controller.checkInLogs.length} records',
            ),
            SizedBox(height: 16.h),
            if (controller.checkInLogs.isEmpty)
              _buildEmptyState('No check-in records this month')
            else
              ...controller.checkInLogs.take(5).map(_buildLogItemFromData),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(color: const Color(0xFFA1A1AA), fontSize: 14.sp),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 32.h),
        child: Text(
          message,
          style: TextStyle(color: const Color(0xFF71717A), fontSize: 14.sp),
        ),
      ),
    );
  }

  Widget _buildLogItemFromData(Map<String, dynamic> log) {
    final habitIcon = log['habit_icon'] as String;
    final habitName = log['habit_name'] as String;
    final dateTime = controller.formatLogDate(log['date'], log['time']);
    return _buildLogItem(
      icon: habitIcon,
      title: habitName,
      subtitle: log['note'] as String?,
      date: dateTime,
    );
  }

  Widget _buildLogItem({
    required String icon,
    required String title,
    String? subtitle,
    required String date,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildLogTimeline(icon),
        SizedBox(width: 12.w),
        Expanded(
          child: _buildLogContent(title: title, subtitle: subtitle, date: date),
        ),
      ],
    );
  }

  Widget _buildLogTimeline(String icon) {
    return Column(
      children: [
        Container(
          width: 32.w,
          height: 32.h,
          decoration: BoxDecoration(
            color: const Color(0xFF13ec37).withOpacity(0.3),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Icon(getHabitIcon(icon), size: 18.sp, color: Colors.white),
          ),
        ),
        Container(width: 1.5.w, height: 40.h, color: const Color(0xFF3F3F46)),
      ],
    );
  }

  Widget _buildLogContent({
    required String title,
    String? subtitle,
    required String date,
  }) {
    return Padding(
      padding: EdgeInsets.only(top: 4.h, bottom: 16.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
          if (subtitle != null && subtitle.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              subtitle,
              style: TextStyle(color: const Color(0xFF71717A), fontSize: 14.sp),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          SizedBox(height: 4.h),
          Text(
            date,
            style: TextStyle(color: const Color(0xFFA1A1AA), fontSize: 12.sp),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyStatistics() {
    return Obx(
      () => Padding(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monthly Statistics',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16.h),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    label: 'Total Streak Days',
                    value: controller.totalStreakDays.value,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: _buildStatCard(
                    label: 'Current Consecutive',
                    value: controller.currentConsecutiveDays.value,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({required String label, required int value}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFF27272A).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            '$value',
            style: TextStyle(
              color: const Color(0xFF13ec37),
              fontSize: 36.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            label,
            style: TextStyle(
              color: const Color(0xFFA1A1AA),
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
