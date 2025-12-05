import 'dart:convert';
import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/db_habit_card/db_habit_card_entity.dart';
import 'package:habit_card/utils/index.dart';
import 'package:screenshot/screenshot.dart';
import 'package:gal/gal.dart';

class HabitCardDailyCardLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();
  final today = Get.arguments['fromToday'] as DateTime;

  late String todayString;

  final dailyCard = Rxn<DailyCard>();

  final userThought = ''.obs;

  final isUnlocked = false.obs;

  final screenshotController = ScreenshotController();

  @override
  void onInit() {
    super.onInit();
    todayString = getDateString(today);
    loadDailyCard();
  }

  Future<void> loadDailyCard() async {
    try {
      final card = await db.getDailyCardByDate(todayString);

      if (card != null) {
        dailyCard.value = card;
        userThought.value = card.userThought ?? '';
        isUnlocked.value = true;
      } else {
        
        await _checkIfCanUnlock();
      }
    } catch (e) {
      errorToast('Failed to load daily card: $e');
    }
  }

  Future<void> _checkIfCanUnlock() async {
    try {
      
      final totalCount = await db.getTodayHabitsCount(todayString);

      if (totalCount == 0) {
        isUnlocked.value = false;
        return;
      }

      final completedCount = await db.getTodayCompletedCount(todayString);

      if (completedCount >= totalCount) {
        
        await _generateDailyCard();
        isUnlocked.value = true;
      } else {
        isUnlocked.value = false;
      }
    } catch (e) {
      isUnlocked.value = false;
    }
  }

  Future<void> _generateDailyCard() async {
    try {
      
      final allHabits = await db.getHabits();
      final todayWeekday = today.weekday;

      final todayHabits = allHabits.where((habit) {
        try {
          final repeatDays = (jsonDecode(habit.repeatDays) as List).cast<int>();
          return repeatDays.contains(todayWeekday);
        } catch (e) {
          return false;
        }
      }).toList();

      int totalDays = 0;
      for (var habit in todayHabits) {
        final days = await db.getConsecutiveDays(habit.id!);
        totalDays += days;
      }
      final avgDays = todayHabits.isEmpty
          ? 0
          : (totalDays / todayHabits.length).round();

      final totalCount = todayHabits.length;
      final completedCount = await db.getTodayCompletedCount(todayString);
      final uncompletedCount = totalCount - completedCount;

      final motivations = _getMotivationalQuotes();
      final randomIndex = today.millisecond % motivations.length;
      final selectedMotivation = motivations[randomIndex];

      final card = DailyCard(
        date: todayString,
        backgroundImageUrl: 'assets/card_bg_${today.day % 5 + 1}.jpg',
        persistenceDays: avgDays,
        completedHabits: completedCount,
        uncompletedHabits: uncompletedCount,
        motivationEn: selectedMotivation['en']!,
        author: selectedMotivation['author'],
        createdAt: DateTime.now().toIso8601String(),
      );

      await db.insertDailyCard(card);
      dailyCard.value = card;

      successToast('Daily card unlocked!');
    } catch (e) {
      errorToast('Failed to generate daily card: $e');
    }
  }

  List<Map<String, String>> _getMotivationalQuotes() {
    return [
      {
        'en': 'The secret of getting ahead is getting started.',
        'author': 'Mark Twain',
      },
      {
        'en':
            'Success is the sum of small efforts repeated day in and day out.',
        'author': 'Robert Collier',
      },
      {
        'en': 'Don\'t watch the clock; do what it does. Keep going.',
        'author': 'Sam Levenson',
      },
      {
        'en': 'The only way to do great work is to love what you do.',
        'author': 'Steve Jobs',
      },
      {
        'en': 'Believe you can and you\'re halfway there.',
        'author': 'Theodore Roosevelt',
      },
    ];
  }

  Future<void> updateThought(String thought) async {
    try {
      if (dailyCard.value == null) return;

      userThought.value = thought;
      await db.updateDailyCardThought(todayString, thought);

      dailyCard.value = dailyCard.value!.copyWith(userThought: thought);
    } catch (e) {
      errorToast('Failed to save thought: $e');
    }
  }

  Future<void> downloadCard() async {
    try {
      
      final hasAccess = await Gal.hasAccess();
      if (!hasAccess) {
        final granted = await Gal.requestAccess();
        if (!granted) {
          errorToast('Storage permission denied');
          return;
        }
      }

      final Uint8List? imageBytes = await screenshotController.capture(
        pixelRatio: 3.0, 
      );

      if (imageBytes == null) {
        errorToast('Failed to capture card');
        return;
      }

      await Gal.putImageBytes(imageBytes, name: 'habit_card_$todayString');

      successToast('Card saved to gallery');
    } catch (e) {
      errorToast('Failed to download card: $e');
    }
  }
}
