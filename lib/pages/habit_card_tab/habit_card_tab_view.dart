import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:habit_card/pages/habit_card_today/habit_card_today_view.dart';
import 'package:habit_card/pages/habit_card_habit_management/habit_card_habit_management_view.dart';
import 'package:habit_card/pages/habit_card_settings/habit_card_settings_view.dart';
import 'habit_card_tab_logic.dart';

class HabitCardTabView extends GetView<HabitCardTabLogic> {
  const HabitCardTabView({super.key});

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HabitCardTodayView(),
      const HabitCardHabitManagementView(),
      const HabitCardSettingsView(),
    ];

    return Obx(
      () => Scaffold(
        body: IndexedStack(
          index: controller.currentIndex.value,
          children: pages,
        ),
        bottomNavigationBar: _buildBottomNavigationBar(),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Obx(
      () => Container(
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          border: Border(
            top: BorderSide(
              color: const Color(0xFF3F3F46).withOpacity(0.5),
              width: 0.5,
            ),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.onTabChange,
          backgroundColor: Colors.black,
          selectedItemColor: const Color(0xFF13ec37),
          unselectedItemColor: const Color(0xFFA1A1AA),
          selectedFontSize: 12.sp,
          unselectedFontSize: 12.sp,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.today_outlined, size: 24.sp),
              activeIcon: Icon(Icons.today, size: 24.sp),
              label: 'Today',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.view_list_outlined, size: 24.sp),
              activeIcon: Icon(Icons.view_list_rounded, size: 24.sp),
              label: 'Habits',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined, size: 24.sp),
              activeIcon: Icon(Icons.settings, size: 24.sp),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
