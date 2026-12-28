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
    this.showDailyTipBanner = true,
    this.compactCards = false,
  });

  final String themeMode;
  final bool showDailyTipBanner;
  final bool compactCards;

  UserSettings copyWith({
    String? themeMode,
    bool? showDailyTipBanner,
    bool? compactCards,
  }) {
    return UserSettings(
      themeMode: themeMode ?? this.themeMode,
      showDailyTipBanner: showDailyTipBanner ?? this.showDailyTipBanner,
      compactCards: compactCards ?? this.compactCards,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode,
        'showDailyTipBanner': showDailyTipBanner,
        'compactCards': compactCards,
      };

  factory UserSettings.fromJson(Map<String, dynamic> json) {
    return UserSettings(
      themeMode: json['themeMode'] as String? ?? 'system',
      showDailyTipBanner: json['showDailyTipBanner'] as bool? ?? true,
      compactCards: json['compactCards'] as bool? ?? false,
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
