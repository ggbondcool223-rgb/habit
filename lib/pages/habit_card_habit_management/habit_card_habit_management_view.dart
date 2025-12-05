import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:habit_card/utils/index.dart';
import 'habit_card_habit_management_logic.dart';

class HabitCardHabitManagementView
    extends GetView<HabitCardHabitManagementLogic> {
  const HabitCardHabitManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            _buildFilterTabs(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: controller.refresh,
                backgroundColor: const Color(0xFF1C1C1E),
                color: const Color(0xFF13ec37),
                child: _buildHabitList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: Row(
        children: [
          SizedBox(width: 48.w),
          Expanded(
            child: Text(
              'Habit Management',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20.sp,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.add_circle_outline,
              color: Colors.white,
              size: 26.sp,
            ),
            onPressed: () async {
              final result = await Get.toNamed('/habit_card_new_habit');
              if (result == true) {
                controller.refresh();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterTabs() {
    return SizedBox(
      height: 44.h,
      child: Obx(() {
        final currentFilter = controller.selectedFilter.value;

        return ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
          itemCount: controller.filterOptions.length,
          itemBuilder: (context, index) {
            final filter = controller.filterOptions[index];
            final isSelected = currentFilter == filter;
            return GestureDetector(
              onTap: () => controller.selectFilter(filter),
              child: Container(
                margin: EdgeInsets.only(right: 8.w),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF13ec37)
                      : const Color(0xFF27272A),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Center(
                  child: Text(
                    filter,
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF102213)
                          : const Color(0xFFA1A1AA),
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }

  Widget _buildHabitList() {
    return Obx(() {
      if (controller.filteredHabits.isEmpty) {
        return _buildEmptyState();
      }

      return ListView.builder(
        padding: EdgeInsets.all(16.w),
        itemCount: controller.filteredHabits.length,
        itemBuilder: (context, index) {
          final habit = controller.filteredHabits[index];
          final streak = controller.getStreak(habit.id!);

          return GestureDetector(
            onTap: () async {
              
              final result = await Get.toNamed(
                '/habit_card_new_habit',
                arguments: habit,
              );
              if (result == true) {
                controller.refresh();
              }
            },
            child: Container(
              margin: EdgeInsets.only(bottom: 12.h),
              padding: EdgeInsets.all(16.w),
              decoration: BoxDecoration(
                color: const Color(0xFF13ec37).withOpacity(0.2),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48.w,
                    height: 48.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1C3220).withOpacity(0.5),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Center(
                      child: Icon(
                        getHabitIcon(habit.icon),
                        size: 24.sp,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  SizedBox(width: 16.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.name,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          '$streak days streak',
                          style: TextStyle(
                            color: const Color(0xFFA1A1AA),
                            fontSize: 14.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 12.w),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF13ec37).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20.r),
                    ),
                    child: Text(
                      '$streak',
                      style: TextStyle(
                        color: const Color(0xFF13ec37),
                        fontSize: 14.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 80.sp, color: const Color(0xFF3F3F46)),
          SizedBox(height: 16.h),
          Text(
            'No habits found',
            style: TextStyle(
              color: const Color(0xFFA1A1AA),
              fontSize: 18.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Create your first habit to get started',
            style: TextStyle(color: const Color(0xFF71717A), fontSize: 14.sp),
          ),
        ],
      ),
    );
  }
}
