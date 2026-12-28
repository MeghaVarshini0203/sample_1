import 'package:shared_preferences/shared_preferences.dart';

/// Abstraction over SharedPreferences for local offline persistence.
class LocalStorageService {
  LocalStorageService(this._prefs);

  final SharedPreferences _prefs;

  static const String _keyThemeMode = 'cashora_theme_mode';
  static const String _keyOnboardingDone = 'cashora_onboarding_done';
  static const String _keyBookmarks = 'cashora_bookmarks';

  /// Initializes [LocalStorageService] with a [SharedPreferences] instance.
  static Future<LocalStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStorageService(prefs);
  }

  String get themeMode => _prefs.getString(_keyThemeMode) ?? 'system';

  Future<bool> setThemeMode(String mode) =>
      _prefs.setString(_keyThemeMode, mode);

  bool get isOnboardingDone => _prefs.getBool(_keyOnboardingDone) ?? false;

  Future<bool> setOnboardingDone(bool value) =>
      _prefs.setBool(_keyOnboardingDone, value);

  List<String> get bookmarks => _prefs.getStringList(_keyBookmarks) ?? const [];

  Future<bool> setBookmarks(List<String> ids) =>
      _prefs.setStringList(_keyBookmarks, ids);
}
