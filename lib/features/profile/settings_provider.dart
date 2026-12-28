import 'package:material_ui/material_ui.dart';
import '../../core/storage/local_storage_service.dart';
import '../../core/storage/storage_models.dart';

/// Reactive settings provider for text scaling, notification preferences, and reset.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider(this._storage) {
    _settings = _storage.userSettings;
  }

  final LocalStorageService _storage;
  late UserSettings _settings;

  UserSettings get settings => _settings;
  double get textScale => _settings.textScale;
  bool get remindersEnabled => _settings.remindersEnabled;
  bool get dailyTipsEnabled => _settings.dailyTipsEnabled;
  int get reminderHour => _settings.reminderHour;
  int get reminderMinute => _settings.reminderMinute;

  Future<void> setTextScale(double scale) async {
    _settings = _settings.copyWith(textScale: scale);
    await _storage.setUserSettings(_settings);
    notifyListeners();
  }

  Future<void> setRemindersEnabled(bool enabled) async {
    _settings = _settings.copyWith(remindersEnabled: enabled);
    await _storage.setUserSettings(_settings);
    notifyListeners();
  }

  Future<void> setDailyTipsEnabled(bool enabled) async {
    _settings = _settings.copyWith(dailyTipsEnabled: enabled);
    await _storage.setUserSettings(_settings);
    notifyListeners();
  }

  Future<void> setReminderTime(int hour, int minute) async {
    _settings = _settings.copyWith(
      reminderHour: hour,
      reminderMinute: minute,
    );
    await _storage.setUserSettings(_settings);
    notifyListeners();
  }
}
