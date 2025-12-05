import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'habit_card_context_management_logic.dart';

class HabitCardContextManagementView
    extends GetView<HabitCardContextManagementLogic> {
  const HabitCardContextManagementView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Check-in Context')),
      body: Obx(
        () => ListView.builder(
          padding: EdgeInsets.all(16.w),
          itemCount: controller.contexts.length,
          itemBuilder: (context, index) {
            final contextItem = controller.contexts[index];
            return _buildContextItem(contextItem, index);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.addContext,
        backgroundColor: const Color(0xFF13ec37),
        child: const Icon(Icons.add, color: Colors.black),
      ),
    );
  }

  Widget _buildContextItem(context, int index) {
    final contextItem = controller.contexts[index];
    final isEnabled = contextItem.isEnabled == 1;

    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: isEnabled
            ? const Color(0xFF1C3220).withOpacity(0.5)
            : const Color(0xFF2C2C2E).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: isEnabled
              ? const Color(0xFF13ec37).withOpacity(0.3)
              : Colors.grey.withOpacity(0.3),
          width: 1.5,
        ),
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
                  color: isEnabled
                      ? const Color(0xFF13ec37).withOpacity(0.2)
                      : Colors.grey.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(
                  Icons.schedule,
                  color: isEnabled ? const Color(0xFF13ec37) : Colors.grey,
                  size: 24.sp,
                ),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      contextItem.name,
                      style: TextStyle(
                        color: isEnabled ? Colors.white : Colors.grey,
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (contextItem.reminderTime != null)
                      Text(
                        contextItem.reminderTime!,
                        style: TextStyle(
                          color: isEnabled
                              ? const Color(0xFF13ec37)
                              : Colors.grey,
                          fontSize: 14.sp,
                        ),
                      ),
                  ],
                ),
              ),
              Switch(
                value: isEnabled,
                onChanged: (_) => controller.toggleContextEnabled(index),
                activeThumbColor: const Color(0xFF13ec37),
              ),
              IconButton(
                icon: Icon(
                  Icons.edit,
                  color: const Color(0xFF13ec37),
                  size: 20.sp,
                ),
                onPressed: () => controller.editContext(index),
              ),
              IconButton(
                icon: Icon(
                  Icons.delete,
                  color: Colors.red.withOpacity(0.8),
                  size: 20.sp,
                ),
                onPressed: () => controller.deleteContext(index),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
