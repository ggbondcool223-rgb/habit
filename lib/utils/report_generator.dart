import 'dart:convert';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:screenshot/screenshot.dart';
import 'package:gal/gal.dart';
import '../db_habit_card/data.dart';
import '../db_habit_card/db_habit_card_entity.dart';
import 'index.dart';

class WeeklyStats {
  final int totalCheckIns;
  final int completionRate;
  final int bestStreak;
  final List<DayStats> calendarData;
  final List<HabitStats> topHabits;
  final DateTime startDate;
  final DateTime endDate;

  WeeklyStats({
    required this.totalCheckIns,
    required this.completionRate,
    required this.bestStreak,
    required this.calendarData,
    required this.topHabits,
    required this.startDate,
    required this.endDate,
  });
}

class DayStats {
  final String weekday;
  final int checkIns;
  final DateTime date;

  DayStats({
    required this.weekday,
    required this.checkIns,
    required this.date,
  });
}

class HabitStats {
  final String name;
  final String icon;
  final int completedDays;
  final int totalDays;

  HabitStats({
    required this.name,
    required this.icon,
    required this.completedDays,
    required this.totalDays,
  });
}

class ReportGenerator {
  final ScreenshotController screenshotController = ScreenshotController();
  final db = Get.find<HabitCardDatabase>();

  Future<String?> generateWeeklyImageReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      
      final stats = await _collectWeeklyStats(startDate, endDate);

      final reportWidget = WeeklyReportWidget(stats: stats);

      final imageBytes = await screenshotController.captureFromWidget(
        Material(
          child: reportWidget,
        ),
        pixelRatio: 3.0,
        context: Get.context!,
      );

      final filePath = await _saveToGallery(imageBytes);

      await db.insertExportHistory(
        ExportHistory(
          exportType: 'weekly',
          exportFormat: 'image',
          dateRangeStart: getDateString(startDate),
          dateRangeEnd: getDateString(endDate),
          filePath: filePath,
          createdAt: DateTime.now().toIso8601String(),
        ),
      );

      return filePath;
    } catch (e) {
      rethrow;
    }
  }

  Future<String> _saveToGallery(Uint8List imageBytes) async {
    try {
      
      final hasAccess = await Gal.hasAccess(toAlbum: false);
      
      if (!hasAccess) {
        
        final granted = await Gal.requestAccess(toAlbum: false);
        
        if (!granted) {
          throw Exception('Permission denied to save to gallery');
        }
      }

      await Gal.putImageBytes(imageBytes);
      return 'gallery';
    } catch (e, stackTrace) {
      
      if (Platform.isIOS) {
        throw Exception('Failed to save to gallery. Please check photo library permissions in Settings.');
      } else {
        throw Exception('Failed to save to gallery: $e');
      }
    }
  }

  Future<WeeklyStats> _collectWeeklyStats(
    DateTime startDate,
    DateTime endDate,
  ) async {
    
    final habits = await db.getHabits();

    final records = await db.getCheckInRecordsByDateRange(
      getDateString(startDate),
      getDateString(endDate),
    );

    final totalCheckIns = records.where((r) => r.status == 1).length;

    int totalExpected = 0;
    for (var habit in habits) {
      for (var i = 0; i < 7; i++) {
        final date = startDate.add(Duration(days: i));
        if (date.isAfter(endDate)) break;
        
        try {
          final repeatDays = jsonDecode(habit.repeatDays) as List;
          if (repeatDays.contains(date.weekday)) {
            totalExpected++;
          }
        } catch (e) {
          continue;
        }
      }
    }

    final completionRate =
        totalExpected > 0 ? ((totalCheckIns / totalExpected) * 100).round() : 0;

    int bestStreak = 0;
    for (var habit in habits) {
      final streak = await db.getConsecutiveDays(habit.id!);
      if (streak > bestStreak) {
        bestStreak = streak;
      }
    }

    final calendarData = <DayStats>[];
    for (var i = 0; i < 7; i++) {
      final date = startDate.add(Duration(days: i));
      if (date.isAfter(endDate)) break;

      final dayRecords = records.where((r) => r.date == getDateString(date)).toList();
      final checkIns = dayRecords.where((r) => r.status == 1).length;

      calendarData.add(DayStats(
        weekday: _getWeekdayName(date.weekday),
        checkIns: checkIns,
        date: date,
      ));
    }

    final topHabits = <HabitStats>[];
    for (var habit in habits) {
      int completed = 0;
      int total = 0;

      for (var i = 0; i < 7; i++) {
        final date = startDate.add(Duration(days: i));
        if (date.isAfter(endDate)) break;

        try {
          final repeatDays = jsonDecode(habit.repeatDays) as List;
          if (repeatDays.contains(date.weekday)) {
            total++;
            final record = records.firstWhereOrNull(
              (r) => r.habitId == habit.id && r.date == getDateString(date),
            );
            if (record != null && record.status == 1) {
              completed++;
            }
          }
        } catch (e) {
          continue;
        }
      }

      if (total > 0) {
        topHabits.add(HabitStats(
          name: habit.name,
          icon: habit.icon,
          completedDays: completed,
          totalDays: total,
        ));
      }
    }

    topHabits.sort((a, b) => b.completedDays.compareTo(a.completedDays));

    return WeeklyStats(
      totalCheckIns: totalCheckIns,
      completionRate: completionRate,
      bestStreak: bestStreak,
      calendarData: calendarData,
      topHabits: topHabits.take(5).toList(),
      startDate: startDate,
      endDate: endDate,
    );
  }

  String _getWeekdayName(int weekday) {
    const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return weekdays[weekday - 1];
  }
}

class WeeklyReportWidget extends StatelessWidget {
  final WeeklyStats stats;

  const WeeklyReportWidget({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1080,
      padding: const EdgeInsets.all(40),
      color: const Color(0xFF1E1E1E),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(),
          const SizedBox(height: 30),
          _buildOverview(),
          const SizedBox(height: 30),
          _buildCalendarHeatmap(),
          const SizedBox(height: 30),
          _buildTopHabits(),
          const SizedBox(height: 30),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'WEEKLY REPORT',
          style: TextStyle(
            fontSize: 36,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          '${_formatDate(stats.startDate)} - ${_formatDate(stats.endDate)}',
          style: TextStyle(fontSize: 20, color: Colors.grey[400]),
        ),
      ],
    );
  }

  Widget _buildOverview() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF13ec37).withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF13ec37).withOpacity(0.3)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem('Check-ins', '${stats.totalCheckIns}', Icons.check_circle),
          _buildStatItem('Completion', '${stats.completionRate}%', Icons.trending_up),
          _buildStatItem('Best Streak', '${stats.bestStreak}d', Icons.local_fire_department),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 40, color: const Color(0xFF13ec37)),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 16, color: Colors.grey[400]),
        ),
      ],
    );
  }

  Widget _buildCalendarHeatmap() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '📅 Calendar',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: stats.calendarData.map((day) {
            return Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  children: [
                    Text(
                      day.weekday,
                      style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                    ),
                    const SizedBox(height: 8),
                    AspectRatio(
                      aspectRatio: 1,
                      child: Container(
                        decoration: BoxDecoration(
                          color: day.checkIns > 0
                              ? const Color(0xFF13ec37)
                              : Colors.grey[800],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            '${day.checkIns}',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: day.checkIns > 0 ? Colors.black : Colors.grey[600],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildTopHabits() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '⭐ Top Habits',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 16),
        ...stats.topHabits.asMap().entries.map((entry) {
          final index = entry.key;
          final habit = entry.value;
          final percentage = (habit.completedDays / habit.totalDays * 100).round();

          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Text(
                  '${index + 1}',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF13ec37),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${habit.completedDays}/${habit.totalDays} days',
                        style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                      ),
                    ],
                  ),
                ),
                Text(
                  '$percentage%',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF13ec37),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }

  Widget _buildFooter() {
    return Center(
      child: Column(
        children: [
          const Text(
            '💪 Keep it up!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF13ec37),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Generated by HabitCard',
            style: TextStyle(fontSize: 14, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}';
  }
}

