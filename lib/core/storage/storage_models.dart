/// Persisted quiz attempt record stored as JSON in local storage.
class StoredQuizResult {
  const StoredQuizResult({
    required this.difficulty,
    required this.score,
    required this.total,
    required this.percentage,
    required this.completedAtIso,
  });

  final String difficulty;
  final int score;
  final int total;
  final int percentage;
  final String completedAtIso;

  Map<String, dynamic> toJson() => {
        'difficulty': difficulty,
        'score': score,
        'total': total,
        'percentage': percentage,
        'completedAtIso': completedAtIso,
      };

  factory StoredQuizResult.fromJson(Map<String, dynamic> json) {
    return StoredQuizResult(
      difficulty: json['difficulty'] as String? ?? 'Beginner',
      score: (json['score'] as num?)?.toInt() ?? 0,
      total: (json['total'] as num?)?.toInt() ?? 0,
      percentage: (json['percentage'] as num?)?.toInt() ?? 0,
      completedAtIso: json['completedAtIso'] as String? ?? '',
    );
  }
}

/// Persisted user preferences and display settings.
class UserSettings {
  const UserSettings({
    this.themeMode = 'system',
    this.textScale = 1.0,
    this.remindersEnabled = false,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.dailyTipsEnabled = true,
  });

  final String themeMode;
  final double textScale;
  final bool remindersEnabled;
  final int reminderHour;
  final int reminderMinute;
  final bool dailyTipsEnabled;

  UserSettings copyWith({
    String? themeMode,
    double? textScale,
    bool? remindersEnabled,
    int? reminderHour,
    int? reminderMinute,
    bool? dailyTipsEnabled,
  }) {
    return UserSettings(
      themeMode: themeMode ?? this.themeMode,
      textScale: textScale ?? this.textScale,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      dailyTipsEnabled: dailyTipsEnabled ?? this.dailyTipsEnabled,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode,
        'textScale': textScale,
        'remindersEnabled': remindersEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'dailyTipsEnabled': dailyTipsEnabled,
      };

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      themeMode: json['themeMode'] as String? ?? 'system',
      textScale: (json['textScale'] as num?)?.toDouble() ?? 1.0,
      remindersEnabled: json['remindersEnabled'] as bool? ?? false,
      reminderHour: (json['reminderHour'] as num?)?.toInt() ?? 9,
      reminderMinute: (json['reminderMinute'] as num?)?.toInt() ?? 0,
      dailyTipsEnabled: json['dailyTipsEnabled'] as bool? ?? true,
    );
  }
}

/// Persisted learning progress snapshot for fast offline restoration.
class LearningProgressSnapshot {
  const LearningProgressSnapshot({
    required this.completedLessonsCount,
    required this.quizzesCompleted,
    required this.bestQuizScore,
    required this.bookmarksCount,
    required this.updatedAtIso,
  });

  final int completedLessonsCount;
  final int quizzesCompleted;
  final int bestQuizScore;
  final int bookmarksCount;
  final String updatedAtIso;

  Map<String, dynamic> toJson() => {
        'completedLessonsCount': completedLessonsCount,
        'quizzesCompleted': quizzesCompleted,
        'bestQuizScore': bestQuizScore,
        'bookmarksCount': bookmarksCount,
        'updatedAtIso': updatedAtIso,
      };

  factory LearningProgressSnapshot.fromJson(Map<String, dynamic> json) {
    return LearningProgressSnapshot(
      completedLessonsCount:
          (json['completedLessonsCount'] as num?)?.toInt() ?? 0,
      quizzesCompleted: (json['quizzesCompleted'] as num?)?.toInt() ?? 0,
      bestQuizScore: (json['bestQuizScore'] as num?)?.toInt() ?? 0,
      bookmarksCount: (json['bookmarksCount'] as num?)?.toInt() ?? 0,
      updatedAtIso: json['updatedAtIso'] as String? ?? '',
    );
  }
}
