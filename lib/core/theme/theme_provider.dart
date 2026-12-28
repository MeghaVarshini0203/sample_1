import 'package:material_ui/material_ui.dart';
import '../storage/local_storage_service.dart';

/// Manages the application's [ThemeMode] with local persistence.
class ThemeProvider extends ChangeNotifier {
  ThemeProvider(this._storage) {
    _loadTheme();
  }

  final LocalStorageService _storage;
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  bool get isDarkMode => _themeMode == ThemeMode.dark;

  void _loadTheme() {
    switch (_storage.themeMode) {
      case 'light':
        _themeMode = ThemeMode.light;
      case 'dark':
        _themeMode = ThemeMode.dark;
      default:
        _themeMode = ThemeMode.system;
    }
  }

  /// Toggles between light and dark themes and saves the preference.
  Future<void> toggleTheme() async {
    final nextMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(nextMode);
  }

  /// Sets an explicit [ThemeMode] and persists it locally.
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _storage.setThemeMode(mode.name);
    notifyListeners();
  }
}
