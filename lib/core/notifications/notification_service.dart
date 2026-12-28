import 'package:flutter/services.dart';

/// Platform-aware local notification service communicating with Android's
/// NotificationManager via [MethodChannel] with safe fallbacks for tests.
class NotificationService {
  const NotificationService();

  static const MethodChannel _channel =
      MethodChannel('com.cashora.cashora/notifications');

  Future<bool> hasPermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>('hasPermission');
      return granted ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> requestPermission() async {
    try {
      final granted = await _channel.invokeMethod<bool>('requestPermission');
      return granted ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return false;
    }
  }

  Future<bool> showSafetyReminder({
    required String title,
    required String body,
  }) async {
    try {
      final shown = await _channel.invokeMethod<bool>(
        'showReminder',
        {'title': title, 'body': body},
      );
      return shown ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return false;
    }
  }

  Future<void> cancelAllReminders() async {
    try {
      await _channel.invokeMethod<void>('cancelReminders');
    } on MissingPluginException {
      // Safe no-op in widget test or non-Android environments.
    } on PlatformException {
      // Safe no-op.
    }
  }
}
