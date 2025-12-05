import 'package:get/get.dart';

import 'habit_card_develop_logic.dart';

class HabitCardDevelopBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(
      HabitCardDevelopLogic(),
      permanent: true,
    );
  }
}
