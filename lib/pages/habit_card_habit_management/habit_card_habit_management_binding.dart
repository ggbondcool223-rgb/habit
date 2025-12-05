import 'package:get/get.dart';
import 'habit_card_habit_management_logic.dart';

class HabitCardHabitManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardHabitManagementLogic());
  }
}

