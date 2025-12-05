import 'package:get/get.dart';
import 'habit_card_habit_library_logic.dart';

class HabitCardHabitLibraryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardHabitLibraryLogic());
  }
}

