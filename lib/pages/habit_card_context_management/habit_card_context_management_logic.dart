import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/db_habit_card/db_habit_card_entity.dart';
import 'package:habit_card/utils/index.dart';
import 'package:habit_card/utils/reminder_scheduler.dart';
import 'package:habit_card/pages/habit_card_today/habit_card_today_logic.dart';
import 'package:habit_card/pages/habit_card_habit_management/habit_card_habit_management_logic.dart';
import 'package:habit_card/pages/habit_card_new_habit/habit_card_new_habit_logic.dart';

class HabitCardContextManagementLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();

  final contexts = <CheckInContext>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadContexts();
  }

  Future<void> _loadContexts() async {
    final contextEntities = await db.getCheckInContexts();
    contexts.value = contextEntities;
  }

  void addContext() {
    final nameController = TextEditingController();
    final reminderTimeController = TextEditingController(text: '10:00');
    final titleController = TextEditingController(text: 'Time to Check In');
    final bodyController = TextEditingController(
      text: 'Don\'t forget your habits!',
    );

    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text(
          'Add Check-in Context',
          style: TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Context Name',
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: 'e.g., Morning',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF13ec37)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reminderTimeController,
                readOnly: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Reminder Time',
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: 'HH:mm',
                  hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                  suffixIcon: const Icon(
                    Icons.access_time,
                    color: Color(0xFF13ec37),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF13ec37)),
                  ),
                ),
                onTap: () async {
                  final currentTime = reminderTimeController.text.split(':');
                  final initialTime = TimeOfDay(
                    hour: int.tryParse(currentTime[0]) ?? 10,
                    minute: int.tryParse(currentTime[1]) ?? 0,
                  );

                  final pickedTime = await showTimePicker(
                    context: Get.context!,
                    initialTime: initialTime,
                    builder: (context, child) {
                      return Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: Color(0xFF13ec37),
                            onPrimary: Colors.black,
                            surface: Color(0xFF1C1C1E),
                            onSurface: Colors.white,
                          ), dialogTheme: DialogThemeData(backgroundColor: const Color(0xFF1C1C1E)),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (pickedTime != null) {
                    final formattedTime =
                        '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
                    reminderTimeController.text = formattedTime;
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Notification Title',
                  labelStyle: const TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF13ec37)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyController,
                style: const TextStyle(color: Colors.white),
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Notification Body',
                  labelStyle: const TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF13ec37)),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final reminderTime = reminderTimeController.text.trim();
              final title = titleController.text.trim();
              final body = bodyController.text.trim();

              if (name.isEmpty) {
                errorToast('Please enter context name');
                return;
              }

              if (contexts.any((c) => c.name == name)) {
                errorToast('Context already exists');
                return;
              }

              final newContext = CheckInContext(
                name: name,
                isEnabled: 1,
                reminderTime: reminderTime,
                notificationTitle: title,
                notificationBody: body,
                createdAt: DateTime.now().toIso8601String(),
              );

              await db.insertCheckInContext(newContext);
              await _loadContexts();
              await _notifyOtherPages();

              final reminderScheduler = Get.find<ReminderScheduler>();
              await reminderScheduler.scheduleAllReminders();

              Get.back();
              successToast('Context added');
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void editContext(int index) {
    final context = contexts[index];
    final nameController = TextEditingController(text: context.name);
    final reminderTimeController = TextEditingController(
      text: context.reminderTime ?? '10:00',
    );
    final titleController = TextEditingController(
      text: context.notificationTitle ?? 'Time to Check In',
    );
    final bodyController = TextEditingController(
      text: context.notificationBody ?? 'Don\'t forget your habits!',
    );

    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text(
          'Edit Check-in Context',
          style: TextStyle(color: Colors.white),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Context Name',
                  labelStyle: const TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF13ec37)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: reminderTimeController,
                readOnly: true,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Reminder Time',
                  labelStyle: const TextStyle(color: Colors.white70),
                  hintText: 'HH:mm',
                  suffixIcon: const Icon(
                    Icons.access_time,
                    color: Color(0xFF13ec37),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF13ec37)),
                  ),
                ),
                onTap: () async {
                  final currentTime = reminderTimeController.text.split(':');
                  final initialTime = TimeOfDay(
                    hour: int.tryParse(currentTime[0]) ?? 10,
                    minute: int.tryParse(currentTime[1]) ?? 0,
                  );

                  final pickedTime = await showTimePicker(
                    context: Get.context!,
                    initialTime: initialTime,
                    builder: (context, child) {
                      return Theme(
                        data: ThemeData.dark().copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: Color(0xFF13ec37),
                            onPrimary: Colors.black,
                            surface: Color(0xFF1C1C1E),
                            onSurface: Colors.white,
                          ), dialogTheme: DialogThemeData(backgroundColor: const Color(0xFF1C1C1E)),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (pickedTime != null) {
                    final formattedTime =
                        '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';
                    reminderTimeController.text = formattedTime;
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titleController,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: 'Notification Title',
                  labelStyle: const TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF13ec37)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bodyController,
                style: const TextStyle(color: Colors.white),
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: 'Notification Body',
                  labelStyle: const TextStyle(color: Colors.white70),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(
                      color: Colors.white.withOpacity(0.3),
                    ),
                  ),
                  focusedBorder: const OutlineInputBorder(
                    borderSide: BorderSide(color: Color(0xFF13ec37)),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              final name = nameController.text.trim();
              final reminderTime = reminderTimeController.text.trim();
              final title = titleController.text.trim();
              final body = bodyController.text.trim();

              if (name.isEmpty) {
                errorToast('Please enter context name');
                return;
              }

              if (name != context.name && contexts.any((c) => c.name == name)) {
                errorToast('Context already exists');
                return;
              }

              final updatedContext = context.copyWith(
                name: name,
                reminderTime: reminderTime,
                notificationTitle: title,
                notificationBody: body,
              );

              await db.updateCheckInContext(updatedContext);
              await _loadContexts();
              await _notifyOtherPages();

              final reminderScheduler = Get.find<ReminderScheduler>();
              await reminderScheduler.scheduleAllReminders();

              Get.back();
              successToast('Context updated');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void deleteContext(int index) {
    final context = contexts[index];
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text(
          'Delete Context',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this check-in context?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              if (context.id != null) {
                await db.deleteCheckInContext(context.id!);
                await _loadContexts();
                await _notifyOtherPages();

                final reminderScheduler = Get.find<ReminderScheduler>();
                await reminderScheduler.scheduleAllReminders();
              }

              Get.back();
              successToast('Context deleted');
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<void> toggleContextEnabled(int index) async {
    final context = contexts[index];
    if (context.id != null) {
      final newEnabled = context.isEnabled == 1 ? 0 : 1;
      await db.toggleCheckInContextEnabled(context.id!, newEnabled);
      await _loadContexts();

      final reminderScheduler = Get.find<ReminderScheduler>();
      await reminderScheduler.scheduleAllReminders();
    }
  }

  Future<void> _notifyOtherPages() async {
    try {
      if (Get.isRegistered<HabitCardTodayLogic>()) {
        final todayLogic = Get.find<HabitCardTodayLogic>();
        await todayLogic.refreshTimePeriods();
      }
    } catch (e) {
    }

    try {
      if (Get.isRegistered<HabitCardHabitManagementLogic>()) {
        final habitManagementLogic = Get.find<HabitCardHabitManagementLogic>();
        await habitManagementLogic.refreshFilterOptions();
      }
    } catch (e) {
    }

    try {
      if (Get.isRegistered<HabitCardNewHabitLogic>()) {
        final newHabitLogic = Get.find<HabitCardNewHabitLogic>();
        await newHabitLogic.refreshContexts();
      }
    } catch (e) {
    }
  }
}
