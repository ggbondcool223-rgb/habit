import 'package:get/get.dart';
import 'package:habit_card/pages/habit_card_today/habit_card_today_logic.dart';
import 'package:habit_card/pages/habit_card_habit_management/habit_card_habit_management_logic.dart';
import 'package:habit_card/pages/habit_card_settings/habit_card_settings_logic.dart';
import 'habit_card_tab_logic.dart';

class HabitCardTabBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardTabLogic());
    Get.lazyPut(() => HabitCardTodayLogic());
    Get.lazyPut(() => HabitCardHabitManagementLogic());
    Get.lazyPut(() => HabitCardSettingsLogic());
  }
}

