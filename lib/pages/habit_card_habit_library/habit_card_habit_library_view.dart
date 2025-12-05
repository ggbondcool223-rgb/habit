import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'habit_card_habit_library_logic.dart';

class HabitCardHabitLibraryView extends GetView<HabitCardHabitLibraryLogic> {
  const HabitCardHabitLibraryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Habit Library'),
      ),
      body: Obx(
        () => ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: controller.habitLibrary.length,
          itemBuilder: (context, index) {
            final habit = controller.habitLibrary[index];
            return _buildHabitItem(habit, index);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.addHabitTemplate,
        backgroundColor: const Color(0xFF13ec37),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildHabitItem(Map<String, dynamic> habit, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFF1C3220).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  habit['name'],
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (habit['description'] != null) ...[
                  SizedBox(height: 4.h),
                  Text(
                    habit['description'],
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14.sp,
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.edit,
              color: const Color(0xFF13ec37),
              size: 20.sp,
            ),
            onPressed: () => controller.editHabitTemplate(index),
          ),
          IconButton(
            icon: Icon(
              Icons.delete,
              color: Colors.red,
              size: 20.sp,
            ),
            onPressed: () => controller.deleteHabitTemplate(index),
          ),
        ],
      ),
    );
  }
}

