import 'package:get/get.dart';
import 'habit_card_pause_management_logic.dart';

class HabitCardPauseManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardPauseManagementLogic());
  }
}

