class Habit {
  final int? id;
  final String name;
  final String icon;
  final String timePeriods;
  final String repeatDays;
  final String? motivation;
  final String createdAt;
  final int isPaused; 
  final String? pauseStartDate; 
  final String? pauseEndDate; 
  final String? pauseReason;

  const Habit({
    this.id,
    required this.name,
    required this.icon,
    required this.timePeriods,
    required this.repeatDays,
    this.motivation,
    required this.createdAt,
    this.isPaused = 0,
    this.pauseStartDate,
    this.pauseEndDate,
    this.pauseReason,
  });

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'] as int?,
      name: map['name'] as String,
      icon: map['icon'] as String,
      timePeriods: map['time_periods'] as String,
      repeatDays: map['repeat_days'] as String,
      motivation: map['motivation'] as String?,
      createdAt: map['created_at'] as String,
      isPaused: map['is_paused'] as int? ?? 0,
      pauseStartDate: map['pause_start_date'] as String?,
      pauseEndDate: map['pause_end_date'] as String?,
      pauseReason: map['pause_reason'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'icon': icon,
      'time_periods': timePeriods,
      'repeat_days': repeatDays,
      'motivation': motivation,
      'created_at': createdAt,
      'is_paused': isPaused,
      'pause_start_date': pauseStartDate,
      'pause_end_date': pauseEndDate,
      'pause_reason': pauseReason,
    };
  }

  Habit copyWith({
    int? id,
    String? name,
    String? icon,
    String? timePeriods,
    String? repeatDays,
    String? motivation,
    String? createdAt,
    int? isPaused,
    String? pauseStartDate,
    String? pauseEndDate,
    String? pauseReason,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      icon: icon ?? this.icon,
      timePeriods: timePeriods ?? this.timePeriods,
      repeatDays: repeatDays ?? this.repeatDays,
      motivation: motivation ?? this.motivation,
      createdAt: createdAt ?? this.createdAt,
      isPaused: isPaused ?? this.isPaused,
      pauseStartDate: pauseStartDate ?? this.pauseStartDate,
      pauseEndDate: pauseEndDate ?? this.pauseEndDate,
      pauseReason: pauseReason ?? this.pauseReason,
    );
  }
}

class CheckInRecord {
  final int? id;
  final int habitId;
  final String date;
  final String time;
  final int status;
  final String? note;

  const CheckInRecord({
    this.id,
    required this.habitId,
    required this.date,
    required this.time,
    required this.status,
    this.note,
  });

  factory CheckInRecord.fromMap(Map<String, dynamic> map) {
    return CheckInRecord(
      id: map['id'] as int?,
      habitId: map['habit_id'] as int,
      date: map['date'] as String,
      time: map['time'] as String,
      status: map['status'] as int,
      note: map['note'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'habit_id': habitId,
      'date': date,
      'time': time,
      'status': status,
      'note': note,
    };
  }

  CheckInRecord copyWith({
    int? id,
    int? habitId,
    String? date,
    String? time,
    int? status,
    String? note,
  }) {
    return CheckInRecord(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      date: date ?? this.date,
      time: time ?? this.time,
      status: status ?? this.status,
      note: note ?? this.note,
    );
  }
}

class DailyCard {
  final int? id;
  final String date;
  final String backgroundImageUrl;
  final int persistenceDays;
  final int completedHabits;
  final int uncompletedHabits;
  final String motivationEn;
  final String? author;
  final String? userThought;
  final String createdAt;

  const DailyCard({
    this.id,
    required this.date,
    required this.backgroundImageUrl,
    required this.persistenceDays,
    required this.completedHabits,
    required this.uncompletedHabits,
    required this.motivationEn,
    this.author,
    this.userThought,
    required this.createdAt,
  });

  factory DailyCard.fromMap(Map<String, dynamic> map) {
    return DailyCard(
      id: map['id'] as int?,
      date: map['date'] as String,
      backgroundImageUrl: map['background_image_url'] as String,
      persistenceDays: map['persistence_days'] as int,
      completedHabits: map['completed_habits'] as int,
      uncompletedHabits: map['uncompleted_habits'] as int,
      motivationEn: map['motivation_en'] as String,
      author: map['author'] as String?,
      userThought: map['user_thought'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'date': date,
      'background_image_url': backgroundImageUrl,
      'persistence_days': persistenceDays,
      'completed_habits': completedHabits,
      'uncompleted_habits': uncompletedHabits,
      'motivation_en': motivationEn,
      'author': author,
      'user_thought': userThought,
      'created_at': createdAt,
    };
  }

  DailyCard copyWith({
    int? id,
    String? date,
    String? backgroundImageUrl,
    int? persistenceDays,
    int? completedHabits,
    int? uncompletedHabits,
    String? motivationEn,
    String? author,
    String? userThought,
    String? createdAt,
  }) {
    return DailyCard(
      id: id ?? this.id,
      date: date ?? this.date,
      backgroundImageUrl: backgroundImageUrl ?? this.backgroundImageUrl,
      persistenceDays: persistenceDays ?? this.persistenceDays,
      completedHabits: completedHabits ?? this.completedHabits,
      uncompletedHabits: uncompletedHabits ?? this.uncompletedHabits,
      motivationEn: motivationEn ?? this.motivationEn,
      author: author ?? this.author,
      userThought: userThought ?? this.userThought,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class DoNotDisturb {
  final int? id;
  final String startTime;
  final String endTime;
  final int isEnabled;
  final String createdAt;

  const DoNotDisturb({
    this.id,
    required this.startTime,
    required this.endTime,
    required this.isEnabled,
    required this.createdAt,
  });

  factory DoNotDisturb.fromMap(Map<String, dynamic> map) {
    return DoNotDisturb(
      id: map['id'] as int?,
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      isEnabled: map['is_enabled'] as int,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'start_time': startTime,
      'end_time': endTime,
      'is_enabled': isEnabled,
      'created_at': createdAt,
    };
  }

  DoNotDisturb copyWith({
    int? id,
    String? startTime,
    String? endTime,
    int? isEnabled,
    String? createdAt,
  }) {
    return DoNotDisturb(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class HabitLibraryItem {
  final int? id;
  final String name;
  final String description;
  final int sortOrder;

  const HabitLibraryItem({
    this.id,
    required this.name,
    required this.description,
    required this.sortOrder,
  });

  factory HabitLibraryItem.fromMap(Map<String, dynamic> map) {
    return HabitLibraryItem(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      sortOrder: map['sort_order'] as int,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'description': description,
      'sort_order': sortOrder,
    };
  }

  HabitLibraryItem copyWith({
    int? id,
    String? name,
    String? description,
    int? sortOrder,
  }) {
    return HabitLibraryItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }
}

class CheckInContext {
  final int? id;
  final String name;
  final int isEnabled;
  final String? reminderTime;
  final String? notificationTitle;
  final String? notificationBody;
  final String createdAt;

  const CheckInContext({
    this.id,
    required this.name,
    this.isEnabled = 1,
    this.reminderTime,
    this.notificationTitle,
    this.notificationBody,
    required this.createdAt,
  });

  factory CheckInContext.fromMap(Map<String, dynamic> map) {
    return CheckInContext(
      id: map['id'] as int?,
      name: map['name'] as String,
      isEnabled: map['is_enabled'] as int? ?? 1,
      reminderTime: map['reminder_time'] as String?,
      notificationTitle: map['notification_title'] as String?,
      notificationBody: map['notification_body'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'name': name,
      'is_enabled': isEnabled,
      'reminder_time': reminderTime,
      'notification_title': notificationTitle,
      'notification_body': notificationBody,
      'created_at': createdAt,
    };
  }

  CheckInContext copyWith({
    int? id,
    String? name,
    int? isEnabled,
    String? reminderTime,
    String? notificationTitle,
    String? notificationBody,
    String? createdAt,
  }) {
    return CheckInContext(
      id: id ?? this.id,
      name: name ?? this.name,
      isEnabled: isEnabled ?? this.isEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      notificationTitle: notificationTitle ?? this.notificationTitle,
      notificationBody: notificationBody ?? this.notificationBody,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class AppSetting {
  final int? id;
  final String key;
  final String value;
  final String updatedAt;

  const AppSetting({
    this.id,
    required this.key,
    required this.value,
    required this.updatedAt,
  });

  factory AppSetting.fromMap(Map<String, dynamic> map) {
    return AppSetting(
      id: map['id'] as int?,
      key: map['key'] as String,
      value: map['value'] as String,
      updatedAt: map['updated_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'key': key,
      'value': value,
      'updated_at': updatedAt,
    };
  }

  AppSetting copyWith({
    int? id,
    String? key,
    String? value,
    String? updatedAt,
  }) {
    return AppSetting(
      id: id ?? this.id,
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

class Challenge {
  final int? id;
  final int habitId;
  final String challengeType; 
  final int targetDays;
  final String startDate; 
  final String endDate; 
  final String status; 
  final int completedDays;
  final String? rewardType; 
  final String? rewardId;
  final String createdAt;
  final String? completedAt;

  const Challenge({
    this.id,
    required this.habitId,
    required this.challengeType,
    required this.targetDays,
    required this.startDate,
    required this.endDate,
    required this.status,
    this.completedDays = 0,
    this.rewardType,
    this.rewardId,
    required this.createdAt,
    this.completedAt,
  });

  factory Challenge.fromMap(Map<String, dynamic> map) {
    return Challenge(
      id: map['id'] as int?,
      habitId: map['habit_id'] as int,
      challengeType: map['challenge_type'] as String,
      targetDays: map['target_days'] as int,
      startDate: map['start_date'] as String,
      endDate: map['end_date'] as String,
      status: map['status'] as String,
      completedDays: map['completed_days'] as int? ?? 0,
      rewardType: map['reward_type'] as String?,
      rewardId: map['reward_id'] as String?,
      createdAt: map['created_at'] as String,
      completedAt: map['completed_at'] as String?,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'habit_id': habitId,
      'challenge_type': challengeType,
      'target_days': targetDays,
      'start_date': startDate,
      'end_date': endDate,
      'status': status,
      'completed_days': completedDays,
      'reward_type': rewardType,
      'reward_id': rewardId,
      'created_at': createdAt,
      'completed_at': completedAt,
    };
  }

  Challenge copyWith({
    int? id,
    int? habitId,
    String? challengeType,
    int? targetDays,
    String? startDate,
    String? endDate,
    String? status,
    int? completedDays,
    String? rewardType,
    String? rewardId,
    String? createdAt,
    String? completedAt,
  }) {
    return Challenge(
      id: id ?? this.id,
      habitId: habitId ?? this.habitId,
      challengeType: challengeType ?? this.challengeType,
      targetDays: targetDays ?? this.targetDays,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      status: status ?? this.status,
      completedDays: completedDays ?? this.completedDays,
      rewardType: rewardType ?? this.rewardType,
      rewardId: rewardId ?? this.rewardId,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}

class ChallengeBadge {
  final int? id;
  final String badgeName; 
  final String badgeIcon;
  final String badgeColor;
  final int requiredDays;
  final String description;

  const ChallengeBadge({
    this.id,
    required this.badgeName,
    required this.badgeIcon,
    required this.badgeColor,
    required this.requiredDays,
    required this.description,
  });

  factory ChallengeBadge.fromMap(Map<String, dynamic> map) {
    return ChallengeBadge(
      id: map['id'] as int?,
      badgeName: map['badge_name'] as String,
      badgeIcon: map['badge_icon'] as String,
      badgeColor: map['badge_color'] as String,
      requiredDays: map['required_days'] as int,
      description: map['description'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'badge_name': badgeName,
      'badge_icon': badgeIcon,
      'badge_color': badgeColor,
      'required_days': requiredDays,
      'description': description,
    };
  }
}

class UserBadge {
  final int? id;
  final int challengeId;
  final int badgeId;
  final String earnedAt;

  const UserBadge({
    this.id,
    required this.challengeId,
    required this.badgeId,
    required this.earnedAt,
  });

  factory UserBadge.fromMap(Map<String, dynamic> map) {
    return UserBadge(
      id: map['id'] as int?,
      challengeId: map['challenge_id'] as int,
      badgeId: map['badge_id'] as int,
      earnedAt: map['earned_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'challenge_id': challengeId,
      'badge_id': badgeId,
      'earned_at': earnedAt,
    };
  }
}

class HabitPause {
  final int? id;
  final int habitId;
  final String startDate;
  final String endDate;
  final String? actualResumeDate;
  final String? reason;
  final String createdAt;

  const HabitPause({
    this.id,
    required this.habitId,
    required this.startDate,
    required this.endDate,
    this.actualResumeDate,
    this.reason,
    required this.createdAt,
  });

  factory HabitPause.fromMap(Map<String, dynamic> map) {
    return HabitPause(
      id: map['id'] as int?,
      habitId: map['habit_id'] as int,
      startDate: map['start_date'] as String,
      endDate: map['end_date'] as String,
      actualResumeDate: map['actual_resume_date'] as String?,
      reason: map['reason'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'habit_id': habitId,
      'start_date': startDate,
      'end_date': endDate,
      'actual_resume_date': actualResumeDate,
      'reason': reason,
      'created_at': createdAt,
    };
  }
}

class ExportHistory {
  final int? id;
  final String exportType; 
  final String exportFormat; 
  final String dateRangeStart;
  final String dateRangeEnd;
  final String? filePath;
  final String createdAt;

  const ExportHistory({
    this.id,
    required this.exportType,
    required this.exportFormat,
    required this.dateRangeStart,
    required this.dateRangeEnd,
    this.filePath,
    required this.createdAt,
  });

  factory ExportHistory.fromMap(Map<String, dynamic> map) {
    return ExportHistory(
      id: map['id'] as int?,
      exportType: map['export_type'] as String,
      exportFormat: map['export_format'] as String,
      dateRangeStart: map['date_range_start'] as String,
      dateRangeEnd: map['date_range_end'] as String,
      filePath: map['file_path'] as String?,
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'export_type': exportType,
      'export_format': exportFormat,
      'date_range_start': dateRangeStart,
      'date_range_end': dateRangeEnd,
      'file_path': filePath,
      'created_at': createdAt,
    };
  }
}
