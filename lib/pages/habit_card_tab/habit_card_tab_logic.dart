import 'package:get/get.dart';
import 'package:habit_card/pages/habit_card_habit_management/habit_card_habit_management_logic.dart';
import 'package:habit_card/pages/habit_card_today/habit_card_today_logic.dart';

class HabitCardTabLogic extends GetxController {
  final currentIndex = 0.obs;

  void onTabChange(int index) {
    final previousIndex = currentIndex.value;
    currentIndex.value = index;

    if (index != previousIndex) {
      _refreshCurrentTab(index);
    }
  }

  void _refreshCurrentTab(int index) {
    try {
      switch (index) {
        case 0: 
          Get.find<HabitCardTodayLogic>().refresh();
          break;
        case 1: 
          Get.find<HabitCardHabitManagementLogic>().refresh();
          break;
        
      }
    } catch (e) {
    }
  }
}

