import 'package:get/get.dart';
import 'habit_card_context_management_logic.dart';

class HabitCardContextManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardContextManagementLogic());
  }
}

