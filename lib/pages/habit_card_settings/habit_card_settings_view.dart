import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'habit_card_settings_logic.dart';

class HabitCardSettingsView extends GetView<HabitCardSettingsLogic> {
  const HabitCardSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
                child: Column(
                  children: [
                    _buildMenuGroup([
                      _buildMenuItem(
                        icon: Icons.library_books,
                        title: 'Habit Library',
                        onTap: controller.goToHabitLibrary,
                      ),
                      _buildMenuItem(
                        icon: Icons.access_time,
                        title: 'Check-in Context',
                        onTap: controller.goToContextManagement,
                      ),
                      _buildMenuItem(
                        icon: Icons.bar_chart,
                        title: 'Statistics',
                        onTap: controller.goToStatistics,
                      ),
                      _buildMenuItem(
                        icon: Icons.calendar_month,
                        title: 'Habit Calendar',
                        onTap: controller.goToHabitCalendar,
                        showDivider: false,
                      ),
                    ]),
                    SizedBox(height: 32.h),
                    _buildMenuGroup([
                      _buildMenuItem(
                        icon: Icons.emoji_events,
                        title: 'My Challenges',
                        subtitle: 'View challenges & badges',
                        onTap: controller.goToChallenges,
                        iconColor: Colors.orange,
                      ),
                      _buildMenuItem(
                        icon: Icons.pause_circle_outline,
                        title: 'Pause History',
                        subtitle: 'View pause records',
                        onTap: controller.goToPauseHistory,
                        iconColor: Colors.yellow.shade700,
                      ),
                      _buildMenuItem(
                        icon: Icons.download,
                        title: 'Export History',
                        subtitle: 'View export records',
                        onTap: controller.goToExportHistory,
                        iconColor: Colors.blue,
                        showDivider: false,
                      ),
                    ]),
                    SizedBox(height: 32.h),
                    _buildMenuGroup([
                      _buildMenuItem(
                        icon: Icons.delete_forever,
                        title: 'Delete All Data',
                        onTap: controller.deleteAllData,
                        showDivider: false,
                        iconColor: Colors.red,
                      ),
                    ]),
                    SizedBox(height: 32.h),
                    _buildMenuGroup([
                      _buildMenuItem(
                        icon: Icons.info,
                        title: 'Version Info',
                        trailing: Obx(
                          () => Text(
                            controller.versionInfo.value,
                            style: TextStyle(
                              color: const Color(0xFF71717A),
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                        onTap: () {},
                        showDivider: false,
                        showArrow: false,
                      ),
                    ]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Text(
        'Settings',
        style: TextStyle(
          color: Colors.white,
          fontSize: 22.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMenuGroup(List<Widget> items) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1C3220).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(children: items),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    String? subtitle,
    Widget? trailing,
    bool showDivider = true,
    bool showArrow = true,
    Color? iconColor,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            child: Row(
              children: [
                Container(
                  width: 40.w,
                  height: 40.h,
                  decoration: BoxDecoration(
                    color: (iconColor ?? const Color(0xFF13ec37)).withOpacity(
                      0.2,
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor ?? const Color(0xFF13ec37),
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                      if (subtitle != null) ...[
                        SizedBox(height: 2.h),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: const Color(0xFF71717A),
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (trailing != null) trailing,
                if (trailing != null) SizedBox(width: 8.w),
                if (showArrow)
                  Icon(
                    Icons.arrow_forward_ios,
                    color: const Color(0xFF71717A),
                    size: 16.sp,
                  ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Padding(
            padding: EdgeInsets.only(left: 64.w),
            child: Divider(
              height: 1.h,
              thickness: 1.h,
              color: const Color(0xFF3F3F46).withOpacity(0.5),
            ),
          ),
      ],
    );
  }
}
