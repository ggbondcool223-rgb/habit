import 'dart:convert';
import 'package:get/get.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'db_habit_card_entity.dart';

class HabitCardDatabase extends GetxService {
  static Database? _database;
  static const String _databaseName = 'habit_card.db';
  static const int _databaseVersion = 8;

  static const String tableHabits = 'habits';
  static const String tableCheckInRecords = 'check_in_records';
  static const String tableDailyCards = 'daily_cards';
  static const String tableDoNotDisturb = 'do_not_disturb';
  static const String tableHabitLibrary = 'habit_library';
  static const String tableCheckInContexts = 'check_in_contexts';
  static const String tableAppSettings = 'app_settings';
  static const String tableChallenges = 'challenges';
  static const String tableChallengeBadges = 'challenge_badges';
  static const String tableUserBadges = 'user_badges';
  static const String tableHabitPauses = 'habit_pauses';
  static const String tableExportHistory = 'export_history';

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, _databaseName);

    return await openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 8) {
      
      await db.execute(
        'ALTER TABLE $tableHabits ADD COLUMN is_paused INTEGER DEFAULT 0',
      );
      await db.execute(
        'ALTER TABLE $tableHabits ADD COLUMN pause_start_date TEXT',
      );
      await db.execute(
        'ALTER TABLE $tableHabits ADD COLUMN pause_end_date TEXT',
      );
      await db.execute('ALTER TABLE $tableHabits ADD COLUMN pause_reason TEXT');

      await db.execute('''
        CREATE TABLE $tableChallenges (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          habit_id INTEGER NOT NULL,
          challenge_type TEXT NOT NULL,
          target_days INTEGER NOT NULL,
          start_date TEXT NOT NULL,
          end_date TEXT NOT NULL,
          status TEXT NOT NULL,
          completed_days INTEGER DEFAULT 0,
          reward_type TEXT,
          reward_id TEXT,
          created_at TEXT NOT NULL,
          completed_at TEXT,
          FOREIGN KEY (habit_id) REFERENCES $tableHabits (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE $tableChallengeBadges (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          badge_name TEXT NOT NULL,
          badge_icon TEXT NOT NULL,
          badge_color TEXT NOT NULL,
          required_days INTEGER NOT NULL,
          description TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE $tableUserBadges (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          challenge_id INTEGER NOT NULL,
          badge_id INTEGER NOT NULL,
          earned_at TEXT NOT NULL,
          FOREIGN KEY (challenge_id) REFERENCES $tableChallenges (id),
          FOREIGN KEY (badge_id) REFERENCES $tableChallengeBadges (id)
        )
      ''');

      await db.execute('''
        CREATE TABLE $tableHabitPauses (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          habit_id INTEGER NOT NULL,
          start_date TEXT NOT NULL,
          end_date TEXT NOT NULL,
          actual_resume_date TEXT,
          reason TEXT,
          created_at TEXT NOT NULL,
          FOREIGN KEY (habit_id) REFERENCES $tableHabits (id) ON DELETE CASCADE
        )
      ''');

      await db.execute('''
        CREATE TABLE $tableExportHistory (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          export_type TEXT NOT NULL,
          export_format TEXT NOT NULL,
          date_range_start TEXT NOT NULL,
          date_range_end TEXT NOT NULL,
          file_path TEXT,
          created_at TEXT NOT NULL
        )
      ''');

      await db.insert(tableChallengeBadges, {
        'badge_name': 'Starter',
        'badge_icon': '🌱',
        'badge_color': 'FF4CAF50',
        'required_days': 7,
        'description': 'Complete 7-day challenge',
      });
      await db.insert(tableChallengeBadges, {
        'badge_name': 'Committed',
        'badge_icon': '💪',
        'badge_color': 'FF2196F3',
        'required_days': 21,
        'description': 'Complete 21-day challenge',
      });
      await db.insert(tableChallengeBadges, {
        'badge_name': 'Master',
        'badge_icon': '🏆',
        'badge_color': 'FFFF9800',
        'required_days': 30,
        'description': 'Complete 30-day challenge',
      });
      await db.insert(tableChallengeBadges, {
        'badge_name': 'Legend',
        'badge_icon': '👑',
        'badge_color': 'FFF44336',
        'required_days': 100,
        'description': 'Complete 100-day challenge',
      });
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableHabitLibrary (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableCheckInContexts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        is_enabled INTEGER DEFAULT 1,
        reminder_time TEXT,
        notification_title TEXT,
        notification_body TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableHabits (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon TEXT NOT NULL,
        time_periods TEXT NOT NULL,
        repeat_days TEXT NOT NULL,
        motivation TEXT,
        created_at TEXT NOT NULL,
        is_paused INTEGER DEFAULT 0,
        pause_start_date TEXT,
        pause_end_date TEXT,
        pause_reason TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableCheckInRecords (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        status INTEGER NOT NULL,
        note TEXT,
        FOREIGN KEY (habit_id) REFERENCES $tableHabits (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableDailyCards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL UNIQUE,
        background_image_url TEXT NOT NULL,
        persistence_days INTEGER NOT NULL,
        completed_habits INTEGER NOT NULL,
        uncompleted_habits INTEGER NOT NULL,
        motivation_en TEXT NOT NULL,
        author TEXT,
        user_thought TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_check_in_habit_id ON $tableCheckInRecords (habit_id)',
    );
    await db.execute(
      'CREATE INDEX idx_check_in_date ON $tableCheckInRecords (date)',
    );
    await db.execute(
      'CREATE INDEX idx_daily_card_date ON $tableDailyCards (date)',
    );

    await db.execute('''
      CREATE TABLE $tableDoNotDisturb (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        is_enabled INTEGER DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableAppSettings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        key TEXT NOT NULL UNIQUE,
        value TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_app_settings_key ON $tableAppSettings (key)',
    );

    final List<Map<String, String>> defaultHabitLibrary = [
      {
        'name': 'Drink Water',
        'description': 'Stay hydrated throughout the day',
      },
      {'name': 'Wake Up Early', 'description': 'Start your day with energy'},
      {'name': 'Make Bed', 'description': 'Keep your bedroom tidy'},
      {'name': 'Cook Healthy Meal', 'description': 'Prepare nutritious food'},
      {'name': 'Clean Room', 'description': 'Maintain a clean space'},
      {'name': 'Take Vitamins', 'description': 'Daily health supplements'},
      {'name': 'Sleep Early', 'description': 'Get quality rest'},
      {'name': 'Skin Care', 'description': 'Daily skincare routine'},
      {'name': 'Morning Run', 'description': 'Start your day with cardio'},
      {'name': 'Gym Workout', 'description': 'Build strength and endurance'},
      {
        'name': 'Yoga Practice',
        'description': 'Improve flexibility and mindfulness',
      },
      {'name': 'Stretching', 'description': 'Keep your body flexible'},
      {'name': 'Walk 10K Steps', 'description': 'Daily walking goal'},
      {'name': 'Swimming', 'description': 'Full body exercise'},
      {'name': 'Cycling', 'description': 'Outdoor cardio activity'},
      {'name': 'Read Books', 'description': 'Expand your knowledge'},
      {'name': 'Learn Language', 'description': 'Practice new language'},
      {'name': 'Online Course', 'description': 'Continue education'},
      {'name': 'Practice Coding', 'description': 'Improve programming skills'},
      {'name': 'Write Journal', 'description': 'Reflect on your day'},
      {'name': 'Watch Tutorial', 'description': 'Learn from videos'},
      {'name': 'Practice Music', 'description': 'Play an instrument'},
      {'name': 'Draw/Paint', 'description': 'Creative expression'},
      {'name': 'Feed Pet', 'description': 'Give food to your pet'},
      {'name': 'Walk Dog', 'description': 'Take your dog outside'},
      {'name': 'Play with Pet', 'description': 'Quality time with pet'},
      {'name': 'Clean Pet Area', 'description': 'Maintain pet hygiene'},
      {'name': 'Groom Pet', 'description': 'Brush and care for pet'},
      {'name': 'Call Family', 'description': 'Stay connected with loved ones'},
      {'name': 'Message Friends', 'description': 'Keep in touch with friends'},
      {'name': 'Video Chat', 'description': 'Face-to-face virtual meeting'},
      {'name': 'Social Activity', 'description': 'Attend social events'},
      {'name': 'Help Others', 'description': 'Do something kind'},
      {'name': 'Network', 'description': 'Professional networking'},
    ];

    for (int i = 0; i < defaultHabitLibrary.length; i++) {
      await db.insert(tableHabitLibrary, {
        'name': defaultHabitLibrary[i]['name'],
        'description': defaultHabitLibrary[i]['description'],
        'sort_order': i,
      });
    }

    final now = DateTime.now().toIso8601String();
    final List<Map<String, dynamic>> defaultContexts = [
      {
        'name': 'Anytime',
        'reminder_time': '00:00',
        'is_enabled': 0,
        'notification_title': 'Time to Check In',
        'notification_body': 'Don\'t forget your habits!',
        'created_at': now,
      },
      {
        'name': 'After waking up',
        'reminder_time': '07:00',
        'is_enabled': 1,
        'notification_title': 'Morning Check-in',
        'notification_body': 'Start your day with good habits!',
        'created_at': now,
      },
      {
        'name': 'Morning',
        'reminder_time': '08:30',
        'is_enabled': 1,
        'notification_title': 'Morning Habits',
        'notification_body': 'Time for your morning routine!',
        'created_at': now,
      },
      {
        'name': 'Noon time',
        'reminder_time': '12:00',
        'is_enabled': 1,
        'notification_title': 'Midday Check-in',
        'notification_body': 'Keep up your good habits!',
        'created_at': now,
      },
      {
        'name': 'Afternoon',
        'reminder_time': '15:00',
        'is_enabled': 1,
        'notification_title': 'Afternoon Habits',
        'notification_body': 'Time for your afternoon routine!',
        'created_at': now,
      },
      {
        'name': 'Evening',
        'reminder_time': '19:00',
        'is_enabled': 1,
        'notification_title': 'Evening Check-in',
        'notification_body': 'Complete your evening habits!',
        'created_at': now,
      },
      {
        'name': 'Before sleep',
        'reminder_time': '21:00',
        'is_enabled': 1,
        'notification_title': 'Bedtime Routine',
        'notification_body': 'Finish your day with good habits!',
        'created_at': now,
      },
    ];

    for (var context in defaultContexts) {
      await db.insert(tableCheckInContexts, context);
    }

    await db.execute('''
      CREATE TABLE $tableChallenges (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER NOT NULL,
        challenge_type TEXT NOT NULL,
        target_days INTEGER NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        status TEXT NOT NULL,
        completed_days INTEGER DEFAULT 0,
        reward_type TEXT,
        reward_id TEXT,
        created_at TEXT NOT NULL,
        completed_at TEXT,
        FOREIGN KEY (habit_id) REFERENCES $tableHabits (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableChallengeBadges (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        badge_name TEXT NOT NULL,
        badge_icon TEXT NOT NULL,
        badge_color TEXT NOT NULL,
        required_days INTEGER NOT NULL,
        description TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableUserBadges (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        challenge_id INTEGER NOT NULL,
        badge_id INTEGER NOT NULL,
        earned_at TEXT NOT NULL,
        FOREIGN KEY (challenge_id) REFERENCES $tableChallenges (id),
        FOREIGN KEY (badge_id) REFERENCES $tableChallengeBadges (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableHabitPauses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        habit_id INTEGER NOT NULL,
        start_date TEXT NOT NULL,
        end_date TEXT NOT NULL,
        actual_resume_date TEXT,
        reason TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (habit_id) REFERENCES $tableHabits (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $tableExportHistory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        export_type TEXT NOT NULL,
        export_format TEXT NOT NULL,
        date_range_start TEXT NOT NULL,
        date_range_end TEXT NOT NULL,
        file_path TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await db.insert(tableChallengeBadges, {
      'badge_name': 'Starter',
      'badge_icon': '🌱',
      'badge_color': 'FF4CAF50',
      'required_days': 7,
      'description': 'Complete 7-day challenge',
    });
    await db.insert(tableChallengeBadges, {
      'badge_name': 'Committed',
      'badge_icon': '💪',
      'badge_color': 'FF2196F3',
      'required_days': 21,
      'description': 'Complete 21-day challenge',
    });
    await db.insert(tableChallengeBadges, {
      'badge_name': 'Master',
      'badge_icon': '🏆',
      'badge_color': 'FFFF9800',
      'required_days': 30,
      'description': 'Complete 30-day challenge',
    });
    await db.insert(tableChallengeBadges, {
      'badge_name': 'Legend',
      'badge_icon': '👑',
      'badge_color': 'FFF44336',
      'required_days': 100,
      'description': 'Complete 100-day challenge',
    });
  }

  Future<int> insertHabit(Habit habit) async {
    try {
      final db = await database;
      return await db.insert(tableHabits, habit.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<int> updateHabit(Habit habit) async {
    try {
      final db = await database;
      return await db.update(
        tableHabits,
        habit.toMap(),
        where: 'id = ?',
        whereArgs: [habit.id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> deleteHabit(int id) async {
    try {
      final db = await database;
      return await db.delete(tableHabits, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Habit>> getHabits() async {
    try {
      final db = await database;
      final maps = await db.query(
        tableHabits,
        orderBy: 'created_at DESC, id DESC',
      );

      return List.generate(maps.length, (i) => Habit.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<Habit?> getHabitById(int id) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableHabits,
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        return Habit.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Habit>> getHabitsByTimePeriod(String timePeriod) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableHabits,
        where: 'time_periods LIKE ?',
        whereArgs: ['%$timePeriod%'],
        orderBy: 'created_at DESC, id DESC',
      );

      return List.generate(maps.length, (i) => Habit.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Habit>> searchHabits(String keyword) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableHabits,
        where: 'name LIKE ?',
        whereArgs: ['%$keyword%'],
        orderBy: 'created_at DESC, id DESC',
      );

      return List.generate(maps.length, (i) => Habit.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<int> insertCheckInRecord(CheckInRecord record) async {
    try {
      final db = await database;
      return await db.insert(tableCheckInRecords, record.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<int> updateCheckInRecord(CheckInRecord record) async {
    try {
      final db = await database;
      return await db.update(
        tableCheckInRecords,
        record.toMap(),
        where: 'id = ?',
        whereArgs: [record.id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> deleteCheckInRecord(int id) async {
    try {
      final db = await database;
      return await db.delete(
        tableCheckInRecords,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<CheckInRecord>> getCheckInRecordsByHabit(int habitId) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableCheckInRecords,
        where: 'habit_id = ?',
        whereArgs: [habitId],
        orderBy: 'date DESC, time DESC, id DESC',
      );

      return List.generate(maps.length, (i) => CheckInRecord.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<List<CheckInRecord>> getCheckInRecordsByDate(String date) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableCheckInRecords,
        where: 'date = ?',
        whereArgs: [date],
        orderBy: 'time DESC, id DESC',
      );

      return List.generate(maps.length, (i) => CheckInRecord.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<CheckInRecord?> getCheckInRecord(int habitId, String date) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableCheckInRecords,
        where: 'habit_id = ? AND date = ?',
        whereArgs: [habitId, date],
      );

      if (maps.isNotEmpty) {
        return CheckInRecord.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<CheckInRecord>> getCheckInRecordsByDateRange(
    String startDate,
    String endDate,
  ) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableCheckInRecords,
        where: 'date >= ? AND date <= ?',
        whereArgs: [startDate, endDate],
        orderBy: 'date DESC, time DESC, id DESC',
      );

      return List.generate(maps.length, (i) => CheckInRecord.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<int> getConsecutiveDays(int habitId) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableCheckInRecords,
        where: 'habit_id = ? AND status = 1',
        whereArgs: [habitId],
        orderBy: 'date DESC',
      );

      if (maps.isEmpty) return 0;

      int consecutiveDays = 0;
      DateTime? previousDate;

      for (var map in maps) {
        final record = CheckInRecord.fromMap(map);
        final currentDate = DateTime.parse(record.date);

        if (previousDate == null) {
          final today = DateTime.now();
          final todayDate = DateTime(today.year, today.month, today.day);
          final recordDate = DateTime(
            currentDate.year,
            currentDate.month,
            currentDate.day,
          );

          final difference = todayDate.difference(recordDate).inDays;
          if (difference > 1) break;

          consecutiveDays = 1;
          previousDate = currentDate;
        } else {
          final diff = previousDate.difference(currentDate).inDays;
          if (diff == 1) {
            consecutiveDays++;
            previousDate = currentDate;
          } else {
            break;
          }
        }
      }

      return consecutiveDays;
    } catch (e) {
      return 0;
    }
  }

  Future<int> getTotalCheckInCount(int habitId) async {
    try {
      final db = await database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM $tableCheckInRecords WHERE habit_id = ? AND status = 1',
        [habitId],
      );

      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<int> insertDailyCard(DailyCard card) async {
    try {
      final db = await database;
      return await db.insert(
        tableDailyCards,
        card.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> updateDailyCard(DailyCard card) async {
    try {
      final db = await database;
      return await db.update(
        tableDailyCards,
        card.toMap(),
        where: 'id = ?',
        whereArgs: [card.id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> deleteDailyCard(int id) async {
    try {
      final db = await database;
      return await db.delete(tableDailyCards, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<DailyCard>> getDailyCards() async {
    try {
      final db = await database;
      final maps = await db.query(
        tableDailyCards,
        orderBy: 'date DESC, id DESC',
      );

      return List.generate(maps.length, (i) => DailyCard.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<DailyCard?> getDailyCardByDate(String date) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableDailyCards,
        where: 'date = ?',
        whereArgs: [date],
      );

      if (maps.isNotEmpty) {
        return DailyCard.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<int> updateDailyCardThought(String date, String thought) async {
    try {
      final db = await database;
      return await db.update(
        tableDailyCards,
        {'user_thought': thought},
        where: 'date = ?',
        whereArgs: [date],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> getTodayHabitsCount(String today) async {
    try {
      final allHabits = await getHabits();
      final weekday = DateTime.parse(today).weekday;

      int count = 0;
      for (var habit in allHabits) {
        try {
          final repeatDays = jsonDecode(habit.repeatDays) as List;
          if (repeatDays.contains(weekday)) {
            count++;
          }
        } catch (e) {
          continue;
        }
      }

      return count;
    } catch (e) {
      return 0;
    }
  }

  Future<int> getTodayCompletedCount(String today) async {
    try {
      final allHabits = await getHabits();
      final weekday = DateTime.parse(today).weekday;

      final todayHabits = allHabits.where((habit) {
        final repeatDays = jsonDecode(habit.repeatDays) as List;
        return repeatDays.contains(weekday);
      }).toList();

      if (todayHabits.isEmpty) {
        return 0;
      }

      final habitIds = todayHabits.map((h) => h.id).toList();

      final db = await database;
      final placeholders = List.filled(habitIds.length, '?').join(',');
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM $tableCheckInRecords WHERE date = ? AND status = 1 AND habit_id IN ($placeholders)',
        [today, ...habitIds],
      );

      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<void> deleteAllData() async {
    try {
      final db = await database;
      await db.delete(tableHabits);
      await db.delete(tableCheckInRecords);
      await db.delete(tableDailyCards);
    } catch (e) {
      rethrow;
    }
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }

  Future<int> insertDoNotDisturb(DoNotDisturb dnd) async {
    try {
      final db = await database;
      return await db.insert(tableDoNotDisturb, dnd.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<int> updateDoNotDisturb(DoNotDisturb dnd) async {
    try {
      final db = await database;
      return await db.update(
        tableDoNotDisturb,
        dnd.toMap(),
        where: 'id = ?',
        whereArgs: [dnd.id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<DoNotDisturb?> getDoNotDisturb() async {
    try {
      final db = await database;
      final maps = await db.query(tableDoNotDisturb, limit: 1);
      if (maps.isNotEmpty) {
        return DoNotDisturb.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<int> toggleDoNotDisturb(int id, int isEnabled) async {
    try {
      final db = await database;
      return await db.update(
        tableDoNotDisturb,
        {'is_enabled': isEnabled},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<HabitLibraryItem>> getHabitLibrary() async {
    try {
      final db = await database;
      final maps = await db.query(tableHabitLibrary, orderBy: 'sort_order ASC');
      return List.generate(
        maps.length,
        (i) => HabitLibraryItem.fromMap(maps[i]),
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> insertHabitLibraryItem(HabitLibraryItem item) async {
    try {
      final db = await database;
      return await db.insert(tableHabitLibrary, item.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<int> updateHabitLibraryItem(HabitLibraryItem item) async {
    try {
      final db = await database;
      return await db.update(
        tableHabitLibrary,
        item.toMap(),
        where: 'id = ?',
        whereArgs: [item.id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> deleteHabitLibraryItem(int id) async {
    try {
      final db = await database;
      return await db.delete(
        tableHabitLibrary,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> saveHabitLibrary(List<Map<String, dynamic>> library) async {
    try {
      final db = await database;
      await db.delete(tableHabitLibrary);
      for (int i = 0; i < library.length; i++) {
        await db.insert(tableHabitLibrary, {
          'name': library[i]['name'],
          'description': library[i]['description'],
          'sort_order': i,
        });
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<CheckInContext>> getCheckInContexts() async {
    try {
      final db = await database;
      final maps = await db.query(
        tableCheckInContexts,
        orderBy: 'reminder_time ASC',
      );
      return List.generate(maps.length, (i) => CheckInContext.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<int> insertCheckInContext(CheckInContext context) async {
    try {
      final db = await database;
      return await db.insert(tableCheckInContexts, context.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<int> updateCheckInContext(CheckInContext context) async {
    try {
      final db = await database;
      return await db.update(
        tableCheckInContexts,
        context.toMap(),
        where: 'id = ?',
        whereArgs: [context.id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> deleteCheckInContext(int id) async {
    try {
      final db = await database;
      return await db.delete(
        tableCheckInContexts,
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> saveCheckInContexts(List<CheckInContext> contexts) async {
    try {
      final db = await database;
      await db.delete(tableCheckInContexts);
      for (var context in contexts) {
        await db.insert(tableCheckInContexts, context.toMap());
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<int> toggleCheckInContextEnabled(int id, int isEnabled) async {
    try {
      final db = await database;
      return await db.update(
        tableCheckInContexts,
        {'is_enabled': isEnabled},
        where: 'id = ?',
        whereArgs: [id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<CheckInContext>> getEnabledCheckInContexts() async {
    try {
      final db = await database;
      final maps = await db.query(
        tableCheckInContexts,
        where: 'is_enabled = ?',
        whereArgs: [1],
        orderBy: 'created_at ASC',
      );
      return List.generate(maps.length, (i) => CheckInContext.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<String?> getAppSetting(String key) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableAppSettings,
        where: 'key = ?',
        whereArgs: [key],
      );
      if (maps.isNotEmpty) {
        return maps.first['value'] as String;
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> setAppSetting(String key, String value) async {
    try {
      final db = await database;
      final now = DateTime.now().toIso8601String();
      await db.insert(tableAppSettings, {
        'key': key,
        'value': value,
        'updated_at': now,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    } catch (e) {
      rethrow;
    }
  }

  Future<bool> getBoolSetting(String key, {bool defaultValue = false}) async {
    try {
      final value = await getAppSetting(key);
      if (value == null) return defaultValue;
      return value.toLowerCase() == 'true';
    } catch (e) {
      return defaultValue;
    }
  }

  Future<void> setBoolSetting(String key, bool value) async {
    await setAppSetting(key, value.toString());
  }

  Future<int> insertChallenge(Challenge challenge) async {
    try {
      final db = await database;
      return await db.insert(tableChallenges, challenge.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<int> updateChallenge(Challenge challenge) async {
    try {
      final db = await database;
      return await db.update(
        tableChallenges,
        challenge.toMap(),
        where: 'id = ?',
        whereArgs: [challenge.id],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Challenge>> getOngoingChallenges(int habitId) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableChallenges,
        where: 'habit_id = ? AND status = ?',
        whereArgs: [habitId, 'ongoing'],
      );
      return List.generate(maps.length, (i) => Challenge.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<Challenge?> getChallengeById(int id) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableChallenges,
        where: 'id = ?',
        whereArgs: [id],
      );
      if (maps.isNotEmpty) {
        return Challenge.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<int> updateChallengeProgress(
    int challengeId,
    int completedDays,
  ) async {
    try {
      final db = await database;
      return await db.update(
        tableChallenges,
        {'completed_days': completedDays},
        where: 'id = ?',
        whereArgs: [challengeId],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> updateChallengeStatus(
    int challengeId,
    String status, {
    String? completedAt,
  }) async {
    try {
      final db = await database;
      final Map<String, dynamic> values = {'status': status};
      if (completedAt != null) {
        values['completed_at'] = completedAt;
      }
      return await db.update(
        tableChallenges,
        values,
        where: 'id = ?',
        whereArgs: [challengeId],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> getCompletedDaysInChallenge({
    required int habitId,
    required String startDate,
    required String endDate,
  }) async {
    try {
      final db = await database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM $tableCheckInRecords WHERE habit_id = ? AND status = 1 AND date >= ? AND date <= ?',
        [habitId, startDate, endDate],
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      return 0;
    }
  }

  Future<List<ChallengeBadge>> getChallengeBadges() async {
    try {
      final db = await database;
      final maps = await db.query(
        tableChallengeBadges,
        orderBy: 'required_days ASC',
      );
      return List.generate(maps.length, (i) => ChallengeBadge.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<ChallengeBadge?> getBadgeByDays(int days) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableChallengeBadges,
        where: 'required_days = ?',
        whereArgs: [days],
      );
      if (maps.isNotEmpty) {
        return ChallengeBadge.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      rethrow;
    }
  }

  Future<int> awardBadge(int challengeId, int badgeId) async {
    try {
      final db = await database;
      return await db.insert(tableUserBadges, {
        'challenge_id': challengeId,
        'badge_id': badgeId,
        'earned_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> pauseHabit({
    required int habitId,
    required String startDate,
    required String endDate,
    String? reason,
  }) async {
    try {
      final db = await database;

      await db.update(
        tableHabits,
        {
          'is_paused': 1,
          'pause_start_date': startDate,
          'pause_end_date': endDate,
          'pause_reason': reason,
        },
        where: 'id = ?',
        whereArgs: [habitId],
      );

      await db.insert(tableHabitPauses, {
        'habit_id': habitId,
        'start_date': startDate,
        'end_date': endDate,
        'reason': reason,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> resumeHabit(int habitId, {String? actualResumeDate}) async {
    try {
      final db = await database;
      final habit = await getHabitById(habitId);
      if (habit == null) return;

      if (habit.pauseEndDate != null) {
        await db.update(
          tableHabitPauses,
          {
            'actual_resume_date':
                actualResumeDate ?? DateTime.now().toIso8601String(),
          },
          where: 'habit_id = ? AND end_date = ? AND actual_resume_date IS NULL',
          whereArgs: [habitId, habit.pauseEndDate],
        );
      }

      await db.update(
        tableHabits,
        {
          'is_paused': 0,
          'pause_start_date': null,
          'pause_end_date': null,
          'pause_reason': null,
        },
        where: 'id = ?',
        whereArgs: [habitId],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<List<HabitPause>> getHabitPauses(int habitId) async {
    try {
      final db = await database;
      final maps = await db.query(
        tableHabitPauses,
        where: 'habit_id = ?',
        whereArgs: [habitId],
        orderBy: 'start_date DESC',
      );
      return List.generate(maps.length, (i) => HabitPause.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }

  Future<void> extendPause(int habitId, String newEndDate) async {
    try {
      final db = await database;
      await db.update(
        tableHabits,
        {'pause_end_date': newEndDate},
        where: 'id = ?',
        whereArgs: [habitId],
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<int> insertExportHistory(ExportHistory export) async {
    try {
      final db = await database;
      return await db.insert(tableExportHistory, export.toMap());
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ExportHistory>> getExportHistory() async {
    try {
      final db = await database;
      final maps = await db.query(
        tableExportHistory,
        orderBy: 'created_at DESC',
      );
      return List.generate(maps.length, (i) => ExportHistory.fromMap(maps[i]));
    } catch (e) {
      rethrow;
    }
  }
}
