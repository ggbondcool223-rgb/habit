import 'package:get/get.dart';
import 'habit_card_challenge_management_logic.dart';

class HabitCardChallengeManagementBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardChallengeManagementLogic());
  }
}

