import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'storage_models.dart';

/// Persistent local database over [SharedPreferences] storing onboarding,
/// bookmarks, quiz results, completed lessons, user settings, and progress.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyThemeMode = 'cashora_theme_mode';
  static const String _keyOnboardingDone = 'cashora_onboarding_done';
  static const String _keyBookmarks = 'cashora_bookmarks';
  static const String _keyCompletedGuides = 'cashora_completed_guides';
  static const String _keyQuizzesCompleted = 'cashora_quizzes_completed';
  static const String _keyBestQuizScore = 'cashora_best_quiz_score';
  static const String _keyQuizHistory = 'cashora_quiz_history';
  static const String _keyUserSettings = 'cashora_user_settings';
  static const String _keyProgressSnapshot = 'cashora_progress_snapshot';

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
  List<String> get bookmarks => _prefs.getStringList(_keyBookmarks) ?? const [];

  Future<bool> setBookmarks(List<String> ids) async {
    final result = await _prefs.setStringList(_keyBookmarks, ids);
    await _syncProgressSnapshot();
    return result;
  }

  // --- Completed Lessons ---
  List<String> get completedGuides =>
      _prefs.getStringList(_keyCompletedGuides) ?? const [];

  Future<bool> setCompletedGuides(List<String> ids) async {
    final result = await _prefs.setStringList(_keyCompletedGuides, ids);
    await _syncProgressSnapshot();
    return result;
  }

  // --- Quiz Results ---
  int get quizzesCompleted => _prefs.getInt(_keyQuizzesCompleted) ?? 0;

  Future<bool> setQuizzesCompleted(int count) =>
      _prefs.setInt(_keyQuizzesCompleted, count);

  int get bestQuizScore => _prefs.getInt(_keyBestQuizScore) ?? 0;

  Future<bool> setBestQuizScore(int percent) =>
      _prefs.setInt(_keyBestQuizScore, percent);

  List<StoredQuizResult> get quizHistory {
    final raw = _prefs.getString(_keyQuizHistory);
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
      _keyQuizHistory,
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
    final raw = _prefs.getString(_keyProgressSnapshot);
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
      _keyProgressSnapshot,
      jsonEncode(snapshot.toJson()),
    );
  }

  /// Resets learning progress, quiz history, and bookmarks while keeping onboarding/settings.
  Future<void> resetLearningProgress() async {
    await _prefs.remove(_keyCompletedGuides);
    await _prefs.remove(_keyQuizzesCompleted);
    await _prefs.remove(_keyBestQuizScore);
    await _prefs.remove(_keyQuizHistory);
    await _prefs.remove(_keyBookmarks);
    await _prefs.remove(_keyProgressSnapshot);
  }

  /// Clears all persisted Cashora local data.
  Future<void> clearAllData() async {
    await _prefs.clear();
  }
}
