import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../components/text_field.dart';
import '../../utils/index.dart';
import 'habit_card_new_habit_logic.dart';

class HabitCardNewHabitView extends GetView<HabitCardNewHabitLogic> {
  const HabitCardNewHabitView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('New Habit'),
        actions: [
          Obx(
            () => controller.isEditMode.value
                ? IconButton(
                    icon: Icon(Icons.delete, color: Colors.red, size: 24.sp),
                    onPressed: controller.deleteHabit,
                  )
                : const SizedBox(),
          ),

          ElevatedButton(
            onPressed: controller.saveHabit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF13ec37),
              foregroundColor: Colors.white,
              elevation: 0,
              minimumSize: Size(60.w, 32.h), 
              padding: EdgeInsets.symmetric(horizontal: 12.w),
            ),
            child: Text(
              'Save',
              style: TextStyle(
                fontSize: 14.sp,
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(title: 'Habit Name', child: _buildHabitNameInput()),
            SizedBox(height: 24.h),
            _buildSection(
              title: 'Check-in Context',
              child: _buildContextChips(),
            ),
            SizedBox(height: 24.h),
            _buildSection(
              title: 'Check-in Frequency',
              child: _buildFrequencySelector(),
            ),
            SizedBox(height: 24.h),
            _buildSection(
              title: 'Select Check-in Icon',
              child: _buildIconSelector(),
            ),
            SizedBox(height: 24.h),
            _buildSection(
              title: 'Motivational Phrase',
              child: _buildMotivationalInput(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: 12.h),
        child,
      ],
    );
  }

  Widget _buildHabitNameInput() {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Obx(
              () => MyTextField(
                value: controller.habitName.value,
                onChange: (value) => controller.habitName.value = value,
                textStyle: TextStyle(color: Colors.white, fontSize: 16.sp),
                hintText: 'Enter habit to track, e.g., Wake up early',
                border: InputBorder.none,
              ),
            ),
          ),
        ),
        SizedBox(width: 12.w),
        GestureDetector(
          onTap: controller.showHabitLibraryPicker,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: const Color(0xFF13ec37).withOpacity(0.15),
              border: Border.all(color: const Color(0xFF13ec37)),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.folder_special,
                  color: const Color(0xFF13ec37),
                  size: 20.sp,
                ),
                SizedBox(width: 6.w),
                Text(
                  'Library',
                  style: TextStyle(
                    color: const Color(0xFF13ec37),
                    fontSize: 14.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContextChips() {
    return Obx(
      () => Wrap(
        spacing: 8.w,
        runSpacing: 8.h,
        children: controller.contexts.map((context) {
          final isSelected = controller.selectedContext.value == context;
          return GestureDetector(
            onTap: () => controller.selectContext(context),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF13ec37)
                    : Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                context,
                style: TextStyle(
                  color: isSelected
                      ? const Color(0xFF102213)
                      : Colors.white.withOpacity(0.8),
                  fontSize: 14.sp,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildFrequencySelector() {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Obx(
        () => Row(
          children: List.generate(days.length, (index) {
            final dayNumber = index + 1; 
            final isSelected = controller.selectedDays.contains(dayNumber);
            return GestureDetector(
              onTap: () => controller.toggleDay(dayNumber),
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                margin: EdgeInsets.only(right: 8.w),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF13ec37)
                      : Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child: Text(
                    days[index],
                    style: TextStyle(
                      color: isSelected
                          ? const Color(0xFF102213)
                          : Colors.white.withOpacity(0.8),
                      fontSize: 14.sp,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }

  Widget _buildIconSelector() {
    return Obx(
      () => GestureDetector(
        onTap: controller.showIconPicker,
        child: Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: Colors.white.withOpacity(0.2)),
          ),
          child: Center(
            child: Container(
              width: 64.w,
              height: 64.h,
              decoration: BoxDecoration(
                color: const Color(0xFF13ec37),
                borderRadius: BorderRadius.circular(12.r),
              ),
              child: Center(
                child: Icon(
                  getHabitIcon(controller.selectedIcon.value),
                  size: 40.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMotivationalInput() {
    return Obx(
      () => Column(
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: MyTextField(
              value: controller.motivation.value,
              onChange: (value) => controller.motivation.value = value,
              textStyle: TextStyle(color: Colors.white, fontSize: 16.sp),
              maxLines: 3,
              hintText: 'Write a phrase to encourage yourself',
              border: InputBorder.none,
              
            ),
          ),
          SizedBox(height: 8.h),
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: controller.generateRandomMotivation,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.shuffle,
                      color: const Color(0xFF13ec37).withOpacity(0.8),
                      size: 16.sp,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      'Generate Random',
                      style: TextStyle(
                        color: const Color(0xFF13ec37).withOpacity(0.8),
                        fontSize: 14.sp,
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
    );
  }
}
