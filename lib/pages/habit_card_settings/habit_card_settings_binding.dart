import 'package:get/get.dart';
import 'habit_card_settings_logic.dart';

class HabitCardSettingsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardSettingsLogic());
  }
}

