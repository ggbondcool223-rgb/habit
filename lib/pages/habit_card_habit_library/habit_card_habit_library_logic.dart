import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/utils/index.dart';

class HabitCardHabitLibraryLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();
  final habitLibrary = <Map<String, dynamic>>[].obs;

  @override
  void onInit() {
    super.onInit();
    _loadHabitLibrary();
  }

  Future<void> _loadHabitLibrary() async {
    final items = await db.getHabitLibrary();
    habitLibrary.value = items
        .map((item) => {'name': item.name, 'description': item.description})
        .toList();
  }

  void addHabitTemplate() {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text(
          'Add Habit Template',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Habit name',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF13ec37)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              style: const TextStyle(color: Colors.white),
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Description (optional)',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF13ec37)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) {
                errorToast('Please enter habit name');
                return;
              }

              final newHabit = {
                'name': nameController.text.trim(),
                'description': descController.text.trim().isEmpty
                    ? null
                    : descController.text.trim(),
              };

              habitLibrary.add(newHabit);
              db.saveHabitLibrary(habitLibrary);
              Get.back();
              successToast('Habit template added');
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void editHabitTemplate(int index) {
    final habit = habitLibrary[index];
    final nameController = TextEditingController(text: habit['name']);
    final descController = TextEditingController(text: habit['description'] ?? '');

    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text(
          'Edit Habit Template',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Habit name',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF13ec37)),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: descController,
              style: const TextStyle(color: Colors.white),
              maxLines: 2,
              decoration: InputDecoration(
                hintText: 'Description (optional)',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
                ),
                focusedBorder: const OutlineInputBorder(
                  borderSide: BorderSide(color: Color(0xFF13ec37)),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) {
                errorToast('Please enter habit name');
                return;
              }

              habitLibrary[index] = {
                'name': nameController.text.trim(),
                'description': descController.text.trim().isEmpty
                    ? null
                    : descController.text.trim(),
              };
              db.saveHabitLibrary(habitLibrary);
              Get.back();
              successToast('Habit template updated');
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void deleteHabitTemplate(int index) {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1C1C1E),
        title: const Text(
          'Delete Template',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this habit template?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              habitLibrary.removeAt(index);
              db.saveHabitLibrary(habitLibrary);
              Get.back();
              successToast('Habit template deleted');
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

