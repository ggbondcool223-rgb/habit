import 'package:get/get.dart';
import 'habit_card_export_history_logic.dart';

class HabitCardExportHistoryBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => HabitCardExportHistoryLogic());
  }
}

