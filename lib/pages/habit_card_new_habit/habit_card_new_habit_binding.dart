import 'package:get/get.dart';
import 'habit_card_new_habit_logic.dart';

class HabitCardNewHabitBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardNewHabitLogic());
  }
}

