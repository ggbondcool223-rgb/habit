import 'package:get/get.dart';
import 'habit_card_statistics_logic.dart';

class HabitCardStatisticsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardStatisticsLogic());
  }
}

