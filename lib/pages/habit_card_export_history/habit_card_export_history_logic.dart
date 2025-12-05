import 'package:get/get.dart';
import '../../db_habit_card/data.dart';
import '../../db_habit_card/db_habit_card_entity.dart';
import '../../utils/index.dart';

class HabitCardExportHistoryLogic extends GetxController {
  final db = Get.find<HabitCardDatabase>();

  final isLoading = false.obs;
  final exports = <ExportHistory>[].obs;

  @override
  void onInit() {
    super.onInit();
    loadData();
  }

  Future<void> loadData() async {
    try {
      isLoading.value = true;
      exports.value = await db.getExportHistory();
    } catch (e) {
      errorToast('Failed to load data: $e');
    } finally {
      isLoading.value = false;
    }
  }
}

