import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/utils/index.dart';
import 'package:package_info_plus/package_info_plus.dart';

class HabitCardSettingsLogic extends GetxController {
  final versionInfo = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadVersionInfo();
  }

  Future<void> loadVersionInfo() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      versionInfo.value = 'v${packageInfo.version}';
    } catch (e) {
      versionInfo.value = 'v1.0.0';
    }
  }

  void goToMyHabits() {
    Get.toNamed('/habit_card_habit_management');
  }

  void goToStatistics() {
    Get.toNamed('/habit_card_statistics');
  }

  void goToHabitCalendar() {
    Get.toNamed('/habit_card_habit_calendar');
  }

  void goToHabitLibrary() {
    Get.toNamed('/habit_card_habit_library');
  }

  void goToContextManagement() {
    Get.toNamed('/habit_card_context_management');
  }

  void showVersionInfo() {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text(
          'Version Info',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'HabitCard',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Obx(
              () => Text(
                'Version: ${versionInfo.value}',
                style: const TextStyle(color: Colors.white70),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'A simple and elegant habit tracking app.',
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Close')),
        ],
      ),
    );
  }

  Future<void> deleteAllData() async {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text(
          'Delete All Data',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete all habits, check-in records, and daily cards? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Get.back();
              try {
                final db = Get.find<HabitCardDatabase>();
                await db.deleteAllData();
                successToast('All data deleted successfully');
              } catch (e) {
                errorToast('Failed to delete data: $e');
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void goToChallenges() {
    Get.toNamed('/habit_card_challenge_management');
  }

  void goToPauseHistory() {
    Get.toNamed('/habit_card_pause_management');
  }

  void goToExportHistory() {
    Get.toNamed('/habit_card_export_history');
  }
}
