import 'package:get/get.dart';
import 'habit_card_today_logic.dart';

class HabitCardTodayBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardTodayLogic());
  }
}

