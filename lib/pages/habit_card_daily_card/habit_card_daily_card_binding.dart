import 'package:get/get.dart';
import 'habit_card_daily_card_logic.dart';

class HabitCardDailyCardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardDailyCardLogic());
  }
}

