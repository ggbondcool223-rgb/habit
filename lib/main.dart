import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:habit_card/db_habit_card/data.dart';
import 'package:habit_card/pages/habit_card_develop/habit_card_develop_binding.dart';
import 'package:habit_card/pages/habit_card_develop/habit_card_develop_view.dart';
import 'package:habit_card/pages/habit_card_export_history/habit_card_export_format.dart';
import 'package:habit_card/utils/notification_manager.dart';
import 'package:habit_card/utils/reminder_scheduler.dart';
import 'package:habit_card/pages/habit_card_tab/habit_card_tab_view.dart';
import 'package:habit_card/pages/habit_card_tab/habit_card_tab_binding.dart';
import 'package:habit_card/pages/habit_card_today/habit_card_today_view.dart';
import 'package:habit_card/pages/habit_card_today/habit_card_today_binding.dart';
import 'package:habit_card/pages/habit_card_habit_management/habit_card_habit_management_view.dart';
import 'package:habit_card/pages/habit_card_habit_management/habit_card_habit_management_binding.dart';
import 'package:habit_card/pages/habit_card_new_habit/habit_card_new_habit_view.dart';
import 'package:habit_card/pages/habit_card_new_habit/habit_card_new_habit_binding.dart';
import 'package:habit_card/pages/habit_card_daily_card/habit_card_daily_card_view.dart';
import 'package:habit_card/pages/habit_card_daily_card/habit_card_daily_card_binding.dart';
import 'package:habit_card/pages/habit_card_settings/habit_card_settings_view.dart';
import 'package:habit_card/pages/habit_card_settings/habit_card_settings_binding.dart';
import 'package:habit_card/pages/habit_card_statistics/habit_card_statistics_view.dart';
import 'package:habit_card/pages/habit_card_statistics/habit_card_statistics_binding.dart';
import 'package:habit_card/pages/habit_card_habit_calendar/habit_card_habit_calendar_view.dart';
import 'package:habit_card/pages/habit_card_habit_calendar/habit_card_habit_calendar_binding.dart';
import 'package:habit_card/pages/habit_card_habit_library/habit_card_habit_library_view.dart';
import 'package:habit_card/pages/habit_card_habit_library/habit_card_habit_library_binding.dart';
import 'package:habit_card/pages/habit_card_context_management/habit_card_context_management_view.dart';
import 'package:habit_card/pages/habit_card_context_management/habit_card_context_management_binding.dart';
import 'package:habit_card/pages/habit_card_challenge_management/habit_card_challenge_management_view.dart';
import 'package:habit_card/pages/habit_card_challenge_management/habit_card_challenge_management_binding.dart';
import 'package:habit_card/pages/habit_card_pause_management/habit_card_pause_management_view.dart';
import 'package:habit_card/pages/habit_card_pause_management/habit_card_pause_management_binding.dart';
import 'package:habit_card/pages/habit_card_export_history/habit_card_export_history_view.dart';
import 'package:habit_card/pages/habit_card_export_history/habit_card_export_history_binding.dart';

const Color primaryColor = Color(0xFF13ec37);
const Color bgColorLight = Color(0xFFF6F8F6);
const Color bgColorDark = Color(0xFF102213);

List<GetPage<dynamic>> Habit = [
  GetPage(
    name: '/',
    page: () => const HabitCardDevelopView(),
    binding: HabitCardDevelopBinding(),
  ),
  GetPage(
    name: '/habit_card_tab',
    page: () => const HabitCardTabView(),
    binding: HabitCardTabBinding(),
  ),
  GetPage(
    name: '/habit_card_today',
    page: () => const HabitCardTodayView(),
    binding: HabitCardTodayBinding(),
  ),
  GetPage(
    name: '/habit_card_habit_management',
    page: () => const HabitCardHabitManagementView(),
    binding: HabitCardHabitManagementBinding(),
  ),
  GetPage(
    name: '/habit_card_habit_format',
    page: () => const HabitCardExportFormat(),
  ),
  GetPage(
    name: '/habit_card_new_habit',
    page: () => const HabitCardNewHabitView(),
    binding: HabitCardNewHabitBinding(),
  ),
  GetPage(
    name: '/habit_card_daily_card',
    page: () => const HabitCardDailyCardView(),
    binding: HabitCardDailyCardBinding(),
  ),
  GetPage(
    name: '/habit_card_settings',
    page: () => const HabitCardSettingsView(),
    binding: HabitCardSettingsBinding(),
  ),
  GetPage(
    name: '/habit_card_statistics',
    page: () => const HabitCardStatisticsView(),
    binding: HabitCardStatisticsBinding(),
  ),
  GetPage(
    name: '/habit_card_habit_calendar',
    page: () => const HabitCardHabitCalendarView(),
    binding: HabitCardHabitCalendarBinding(),
  ),
  GetPage(
    name: '/habit_card_habit_library',
    page: () => const HabitCardHabitLibraryView(),
    binding: HabitCardHabitLibraryBinding(),
  ),
  GetPage(
    name: '/habit_card_context_management',
    page: () => const HabitCardContextManagementView(),
    binding: HabitCardContextManagementBinding(),
  ),
  GetPage(
    name: '/habit_card_challenge_management',
    page: () => const HabitCardChallengeManagementView(),
    binding: HabitCardChallengeManagementBinding(),
  ),
  GetPage(
    name: '/habit_card_pause_management',
    page: () => const HabitCardPauseManagementView(),
    binding: HabitCardPauseManagementBinding(),
  ),
  GetPage(
    name: '/habit_card_export_history',
    page: () => const HabitCardExportHistoryView(),
    binding: HabitCardExportHistoryBinding(),
  ),
];


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      statusBarBrightness: Brightness.dark,
    ),
  );

  final db = HabitCardDatabase();
  Get.put(db);

  final notificationManager = NotificationManager();
  await notificationManager.initialize();
  Get.put(notificationManager);

  await notificationManager.requestPermissions();

  final reminderScheduler = ReminderScheduler();
  Get.put(reminderScheduler);

  await reminderScheduler.scheduleAllReminders();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: ScreenUtilInit(
        designSize: const Size(375, 812),
        minTextAdapt: true,
        splitScreenMode: true,
        builder: (context, child) {
          return GetMaterialApp(
            debugShowCheckedModeBanner: false,
            getPages: Habit,
            initialRoute: '/',
            theme: ThemeData(
              useMaterial3: true,
              primaryColor: primaryColor,
              scaffoldBackgroundColor: bgColorLight,
              colorScheme: const ColorScheme.light(
                primary: primaryColor,
                surface: Color(0xFFFFFFFF),
              ),
              appBarTheme: AppBarTheme(
                toolbarHeight: 48,
                elevation: 0,
                scrolledUnderElevation: 0,
                centerTitle: true,
                titleTextStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
                backgroundColor: const Color.fromARGB(255, 29, 29, 29),
                iconTheme: const IconThemeData(size: 20, color: Colors.white),
                systemOverlayStyle: const SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.light,
                  statusBarBrightness: Brightness.dark,
                ),
              ),
              inputDecorationTheme: const InputDecorationTheme(
                border: OutlineInputBorder(
                  borderSide: BorderSide.none,
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
              ),
              dividerTheme: DividerThemeData(
                thickness: 1,
                color: Colors.grey[200],
              ),
            ),
          );
        },
      ),
    );
  }
}
