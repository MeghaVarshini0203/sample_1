import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_models.dart';

/// Persistent local database over [SharedPreferences] storing onboarding,
/// bookmarks, quiz results, completed lessons, user settings, and progress.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;
  String? _userScope;

  SharedPreferences get prefs => _prefs;

  String _scoped(String baseKey) =>
      _userScope == null || _userScope!.isEmpty
          ? baseKey
          : '${baseKey}__${_userScope!}';

  /// Associates learning progress, bookmarks, and quiz records with [uid].
  Future<void> setActiveUserScope(String? uid) async {
    _userScope = uid;
  }

  static const String _keyThemeMode = 'cashora_theme_mode';
  static const String _keyOnboardingDone = 'cashora_onboarding_done';
  static const String _keyBookmarks = 'cashora_bookmarks';
  static const String _keyCompletedGuides = 'cashora_completed_guides';
  static const String _keyQuizzesCompleted = 'cashora_quizzes_completed';
  static const String _keyBestQuizScore = 'cashora_best_quiz_score';
  static const String _keyQuizHistory = 'cashora_quiz_history';
  static const String _keyUserSettings = 'cashora_user_settings';
  static const String _keyProgressSnapshot = 'cashora_progress_snapshot';
  static const String _keySavedQuestions = 'cashora_saved_questions';
  static const String _keyTotalPoints = 'cashora_total_points';
  static const String _keyStreakDays = 'cashora_streak_days';
  static const String _keyLastActiveDate = 'cashora_last_active_date';
  static const String _keyDailyGoal = 'cashora_daily_goal';
  static const String _keyWeeklyGoalQuizzes = 'cashora_weekly_goal_quizzes';
  static const String _keyCompletedChallenges = 'cashora_completed_challenges';
  static const String _keyTopicAccuracy = 'cashora_topic_accuracy';
  static const String _keyRewardedLessons = 'cashora_rewarded_lessons';
  static const String _keyRewardedQuizzes = 'cashora_rewarded_quizzes';
  static const String _keyUnlockedRewards = 'cashora_unlocked_rewards';

  /// Initializes [LocalStorageService] with a [SharedPreferences] instance.
  static Future<LocalStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  // --- Onboarding ---
  bool get isOnboardingDone => _prefs.getBool(_keyOnboardingDone) ?? false;

  Future<bool> setOnboardingDone(bool value) =>
      _prefs.setBool(_keyOnboardingDone, value);

  // --- Settings & Theme ---
  String get themeMode => _prefs.getString(_keyThemeMode) ?? 'system';

  Future<bool> setThemeMode(String mode) async {
    final updated = userSettings.copyWith(themeMode: mode);
    await setUserSettings(updated);
    return _prefs.setString(_keyThemeMode, mode);
  }

  UserSettings get userSettings {
    final raw = _prefs.getString(_keyUserSettings);
    if (raw == null || raw.isEmpty) {
      return UserSettings(themeMode: themeMode);
    }
    try {
      return UserSettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return UserSettings(themeMode: themeMode);
    }
  }

  Future<bool> setUserSettings(UserSettings settings) {
    return _prefs.setString(_keyUserSettings, jsonEncode(settings.toJson()));
  }

  // --- Bookmarks ---
  List<String> get bookmarks =>
      _prefs.getStringList(_scoped(_keyBookmarks)) ?? const [];

  Future<bool> setBookmarks(List<String> ids) async {
    final result = await _prefs.setStringList(_scoped(_keyBookmarks), ids);
    await _syncProgressSnapshot();
    return result;
  }

  // --- Completed Lessons ---
  List<String> get completedGuides =>
      _prefs.getStringList(_scoped(_keyCompletedGuides)) ?? const [];

  Future<bool> setCompletedGuides(List<String> ids) async {
    final result =
        await _prefs.setStringList(_scoped(_keyCompletedGuides), ids);
    await _syncProgressSnapshot();
    return result;
  }

  // --- Quiz Results ---
  int get quizzesCompleted =>
      _prefs.getInt(_scoped(_keyQuizzesCompleted)) ?? 0;

  Future<bool> setQuizzesCompleted(int count) =>
      _prefs.setInt(_scoped(_keyQuizzesCompleted), count);

  int get bestQuizScore => _prefs.getInt(_scoped(_keyBestQuizScore)) ?? 0;

  Future<bool> setBestQuizScore(int percent) =>
      _prefs.setInt(_scoped(_keyBestQuizScore), percent);

  List<StoredQuizResult> get quizHistory {
    final raw = _prefs.getString(_scoped(_keyQuizHistory));
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => StoredQuizResult.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> addQuizResult(StoredQuizResult record) async {
    final history = List<StoredQuizResult>.from(quizHistory)..insert(0, record);
    await _prefs.setString(
      _scoped(_keyQuizHistory),
      jsonEncode(history.map((e) => e.toJson()).toList()),
    );
    await setQuizzesCompleted(quizzesCompleted + 1);
    if (record.percentage > bestQuizScore) {
      await setBestQuizScore(record.percentage);
    }
    await _syncProgressSnapshot();
  }

  // --- Learning Progress Snapshot ---
  LearningProgressSnapshot get progressSnapshot {
    final raw = _prefs.getString(_scoped(_keyProgressSnapshot));
    if (raw != null && raw.isNotEmpty) {
      try {
        return LearningProgressSnapshot.fromJson(
          jsonDecode(raw) as Map<String, dynamic>,
        );
      } catch (_) {}
    }
    return LearningProgressSnapshot(
      completedLessonsCount: completedGuides.length,
      quizzesCompleted: quizzesCompleted,
      bestQuizScore: bestQuizScore,
      bookmarksCount: bookmarks.length,
      updatedAtIso: DateTime.now().toIso8601String(),
    );
  }

  Future<bool> _syncProgressSnapshot() {
    final snapshot = LearningProgressSnapshot(
      completedLessonsCount: completedGuides.length,
      quizzesCompleted: quizzesCompleted,
      bestQuizScore: bestQuizScore,
      bookmarksCount: bookmarks.length,
      updatedAtIso: DateTime.now().toIso8601String(),
    );
    return _prefs.setString(
      _scoped(_keyProgressSnapshot),
      jsonEncode(snapshot.toJson()),
    );
  }

  /// Resets learning progress, quiz history, and bookmarks while keeping onboarding/settings.
  Future<void> resetLearningProgress() async {
    await _prefs.remove(_scoped(_keyCompletedGuides));
    await _prefs.remove(_scoped(_keyQuizzesCompleted));
    await _prefs.remove(_scoped(_keyBestQuizScore));
    await _prefs.remove(_scoped(_keyQuizHistory));
    await _prefs.remove(_scoped(_keyBookmarks));
    await _prefs.remove(_scoped(_keyProgressSnapshot));
    await _prefs.remove(_scoped(_keySavedQuestions));
    await _prefs.remove(_scoped(_keyTotalPoints));
    await _prefs.remove(_scoped(_keyStreakDays));
    await _prefs.remove(_scoped(_keyLastActiveDate));
    await _prefs.remove(_scoped(_keyCompletedChallenges));
    await _prefs.remove(_scoped(_keyTopicAccuracy));
    await _prefs.remove(_scoped(_keyRewardedLessons));
    await _prefs.remove(_scoped(_keyRewardedQuizzes));
    await _prefs.remove(_scoped(_keyUnlockedRewards));
  }

  // --- Saved Questions, Points, Streaks & Challenges ---
  List<String> get savedQuestionIds =>
      _prefs.getStringList(_keySavedQuestions) ?? const [];

  Future<bool> setSavedQuestionIds(List<String> ids) =>
      _prefs.setStringList(_keySavedQuestions, ids);

  int get totalPoints => _prefs.getInt(_keyTotalPoints) ?? 0;

  Future<bool> addPoints(int delta) =>
      _prefs.setInt(_keyTotalPoints, totalPoints + delta);

  int get streakDays => _prefs.getInt(_keyStreakDays) ?? 0;

  Future<void> recordDailyActivity() async {
    final now = DateTime.now();
    final today =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final last = _prefs.getString(_keyLastActiveDate);
    if (last == today) return;
    if (last != null) {
      final lastDate = DateTime.tryParse(last);
      if (lastDate != null &&
          DateTime(now.year, now.month, now.day)
                  .difference(DateTime(lastDate.year, lastDate.month, lastDate.day))
                  .inDays ==
              1) {
        await _prefs.setInt(_keyStreakDays, streakDays + 1);
      } else {
        await _prefs.setInt(_keyStreakDays, 1);
      }
    } else {
      await _prefs.setInt(_keyStreakDays, 1);
    }
    await _prefs.setString(_keyLastActiveDate, today);
  }

  int get dailyGoalLessons => _prefs.getInt(_keyDailyGoal) ?? 3;

  Future<bool> setDailyGoalLessons(int goal) =>
      _prefs.setInt(_keyDailyGoal, goal);

  int get weeklyGoalQuizzes => _prefs.getInt(_keyWeeklyGoalQuizzes) ?? 3;

  Future<bool> setWeeklyGoalQuizzes(int goal) =>
      _prefs.setInt(_keyWeeklyGoalQuizzes, goal);

  List<String> get completedChallenges =>
      _prefs.getStringList(_keyCompletedChallenges) ?? const [];

  Future<bool> completeChallenge(String id) {
    final next = Set<String>.from(completedChallenges)..add(id);
    return _prefs.setStringList(_keyCompletedChallenges, next.toList());
  }

  List<String> get rewardedLessons =>
      _prefs.getStringList(_keyRewardedLessons) ?? const [];

  /// Awards [points] for completing [lessonId] at most once. Returns true if awarded.
  Future<bool> awardLessonPoints(String lessonId, {int points = 25}) async {
    final rewarded = Set<String>.from(rewardedLessons);
    if (rewarded.contains(lessonId)) return false;
    rewarded.add(lessonId);
    await _prefs.setStringList(_keyRewardedLessons, rewarded.toList());
    await addPoints(points);
    await recordDailyActivity();
    return true;
  }

  List<String> get rewardedQuizzes =>
      _prefs.getStringList(_keyRewardedQuizzes) ?? const [];

  /// Awards [points] for [quizAttemptKey] at most once. Returns true if awarded.
  Future<bool> awardQuizPoints(String quizAttemptKey, int points) async {
    final rewarded = Set<String>.from(rewardedQuizzes);
    if (rewarded.contains(quizAttemptKey)) return false;
    rewarded.add(quizAttemptKey);
    await _prefs.setStringList(_keyRewardedQuizzes, rewarded.toList());
    if (points > 0) {
      await addPoints(points);
    }
    await recordDailyActivity();
    return true;
  }

  List<String> get unlockedRewards =>
      _prefs.getStringList(_keyUnlockedRewards) ?? const [];

  /// Claims a reward [rewardId] once if [totalPoints] >= [requiredPoints].
  Future<bool> unlockReward(String rewardId, int requiredPoints) async {
    final current = Set<String>.from(unlockedRewards);
    if (current.contains(rewardId) || totalPoints < requiredPoints) {
      return false;
    }
    current.add(rewardId);
    await _prefs.setStringList(_keyUnlockedRewards, current.toList());
    return true;
  }

  Map<String, ({int correct, int total})> get topicAccuracy {
    final raw = _prefs.getString(_keyTopicAccuracy);
    if (raw == null || raw.isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((key, value) {
        final m = value as Map<String, dynamic>;
        return MapEntry(
          key,
          (
            correct: (m['correct'] as num?)?.toInt() ?? 0,
            total: (m['total'] as num?)?.toInt() ?? 0,
          ),
        );
      });
    } catch (_) {
      return const {};
    }
  }

  Future<void> recordTopicResult(String topicKey, bool isCorrect) async {
    final current = Map<String, ({int correct, int total})>.from(topicAccuracy);
    final prev = current[topicKey] ?? (correct: 0, total: 0);
    current[topicKey] = (
      correct: prev.correct + (isCorrect ? 1 : 0),
      total: prev.total + 1,
    );
    final encoded = current.map(
      (k, v) => MapEntry(k, {'correct': v.correct, 'total': v.total}),
    );
    await _prefs.setString(_keyTopicAccuracy, jsonEncode(encoded));
  }

  /// Clears all persisted Cashora local data.
  Future<void> clearAllData() async {
    await _prefs.clear();
  }
}
