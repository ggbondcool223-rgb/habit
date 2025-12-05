import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../components/habit_card_challenge_dialog.dart';
import '../../db_habit_card/data.dart';
import '../../db_habit_card/db_habit_card_entity.dart';
import '../../utils/index.dart';

class HabitCardChallengeManagementLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();

  final isLoading = false.obs;
  final challenges = <Map<String, dynamic>>[].obs;
  final badges = <ChallengeBadge>[].obs;

  final activeChallenges = 0.obs;
  final completedChallenges = 0.obs;
  final failedChallenges = 0.obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;

      final allHabits = await db.getHabits();
      final challengeList = <Map<String, dynamic>>[];
      
      int active = 0;
      int completed = 0;
      int failed = 0;

      for (var habit in allHabits) {
        final habitChallenges = await db.getOngoingChallenges(habit.id!);
        for (var challenge in habitChallenges) {
          challengeList.add({
            'habit': habit,
            'challenge': challenge,
          });
          
          if (challenge.status == 'ongoing') {
            active++;
          } else if (challenge.status == 'completed') {
            completed++;
          } else if (challenge.status == 'failed') {
            failed++;
          }
        }
      }

      challenges.value = challengeList;
      activeChallenges.value = active;
      completedChallenges.value = completed;
      failedChallenges.value = failed;

      badges.value = await db.getChallengeBadges();
    } catch (e) {
      errorToast('Failed to load data: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void showAddChallengeDialog() async {
    try {
      
      final allHabits = await db.getHabits();
      
      if (allHabits.isEmpty) {
        errorToast('Please create a habit first');
        return;
      }

      final selectedHabit = await Get.dialog<Habit>(
        AlertDialog(
          backgroundColor: const Color(0xFF1E1E1E),
          title: const Text(
            'Select Habit',
            style: TextStyle(color: Colors.white),
          ),
          content: SizedBox(
            width: double.maxFinite,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: allHabits.length,
              itemBuilder: (context, index) {
                final habit = allHabits[index];
                return ListTile(
                  leading: Icon(
                    getHabitIcon(habit.icon),
                    color: const Color(0xFF13ec37),
                  ),
                  title: Text(
                    habit.name,
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () => Get.back(result: habit),
                );
              },
            ),
          ),
        ),
      );

      if (selectedHabit != null) {
        
        final existingChallenges = await db.getOngoingChallenges(selectedHabit.id!);
        if (existingChallenges.isNotEmpty) {
          errorToast('This habit already has an active challenge');
          return;
        }

        Get.dialog(
          ChallengeDialog(
            habit: selectedHabit,
            onChallengeCreated: () {
              loadData();
            },
          ),
        );
      }
    } catch (e) {
      errorToast('Failed to show dialog: $e');
    }
  }

  Future<void> deleteChallenge(Challenge challenge) async {
    Get.dialog(
      AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: const Text(
          'Delete Challenge',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          'Are you sure you want to delete this challenge? This action cannot be undone.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Get.back();
              try {
                await db.updateChallengeStatus(
                  challenge.id!,
                  'abandoned',
                );
                successToast('Challenge deleted');
                loadData();
              } catch (e) {
                errorToast('Failed to delete challenge: $e');
              }
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

