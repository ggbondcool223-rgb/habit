import 'package:get/get.dart';
import 'habit_card_habit_calendar_logic.dart';

class HabitCardHabitCalendarBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardHabitCalendarLogic());
  }
}

