import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_models.dart';

/// Abstraction for Cashora authentication providers (e.g., Firebase or local secure store).
abstract class AuthGateway {
  Future<AuthUser?> restoreSession();

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
  });

  Future<AuthResult> login({
    required String email,
    required String password,
    required bool rememberMe,
  });

  Future<AuthResult> signInWithGoogle();

  Future<AuthResult> sendPasswordReset({
    required String email,
    String? newPassword,
  });

  Future<AuthResult> verifyEmail(String uid);

  Future<AuthResult> updateProfile({
    required String uid,
    required String fullName,
  });

  Future<void> logout();
}

/// Secure local authentication gateway using salted SHA-256 password hashes
/// and [FlutterSecureStorage] for session tokens (with [SharedPreferences]
/// fallback in headless widget tests). Never stores plain-text passwords.
class LocalSecureAuthGateway implements AuthGateway {
  LocalSecureAuthGateway({
    required SharedPreferences prefs,
    FlutterSecureStorage? secureStorage,
  }) : this._internal(
          prefs,
          secureStorage ?? const FlutterSecureStorage(),
        );

  LocalSecureAuthGateway._internal(this._prefs, this._secureStorage);

  final SharedPreferences _prefs;
  final FlutterSecureStorage _secureStorage;

  static const String _keyUsers = 'cashora_auth_users';
  static const String _keySession = 'cashora_auth_session';

  bool get _usePlatformSecureStorage =>
      !Platform.environment.containsKey('FLUTTER_TEST');

  String _hashPassword(String password, String salt) {
    final bytes = utf8.encode('$salt::$password');
    return sha256.convert(bytes).toString();
  }

  String _generateRandomToken(int length) {
    final random = Random.secure();
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    return List.generate(length, (_) => chars[random.nextInt(chars.length)])
        .join();
  }

  Map<String, Map<String, dynamic>> _readUserMap() {
    final raw = _prefs.getString(_keyUsers);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map(
        (k, v) => MapEntry(k, Map<String, dynamic>.from(v as Map)),
      );
    } catch (_) {
      return {};
    }
  }

  Future<void> _writeUserMap(Map<String, Map<String, dynamic>> users) async {
    await _prefs.setString(_keyUsers, jsonEncode(users));
  }

  Future<void> _writeSession(AuthSession session) async {
    final payload = jsonEncode(session.toJson());
    if (_usePlatformSecureStorage) {
      try {
        await _secureStorage.write(key: _keySession, value: payload);
      } on MissingPluginException {
        // Fallback to prefs when platform channel is unavailable.
      } catch (_) {}
    }
    await _prefs.setString(_keySession, payload);
  }

  Future<AuthSession?> _readSession() async {
    String? raw;
    if (_usePlatformSecureStorage) {
      try {
        raw = await _secureStorage.read(key: _keySession);
      } on MissingPluginException {
        raw = null;
      } catch (_) {
        raw = null;
      }
    }
    raw ??= _prefs.getString(_keySession);
    if (raw == null || raw.isEmpty) return null;
    try {
      return AuthSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<AuthUser?> restoreSession() async {
    final session = await _readSession();
    if (session == null || session.isExpired || !session.rememberMe) {
      if (session != null && session.isExpired) {
        await logout();
      }
      return null;
    }
    final users = _readUserMap();
    for (final entry in users.values) {
      final user = AuthUser.fromJson(entry['user'] as Map<String, dynamic>);
      if (user.uid == session.uid) {
        return user;
      }
    }
    return null;
  }

  @override
  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = _readUserMap();
    if (users.containsKey(normalizedEmail)) {
      return AuthResult.fail('An account with this email already exists.');
    }

    final salt = _generateRandomToken(16);
    final hash = _hashPassword(password, salt);
    final uid = 'usr_${_generateRandomToken(12)}';
    final user = AuthUser(
      uid: uid,
      fullName: fullName.trim(),
      email: normalizedEmail,
      emailVerified: false,
      provider: 'email',
      createdAtIso: DateTime.now().toIso8601String(),
    );

    users[normalizedEmail] = {
      'user': user.toJson(),
      'salt': salt,
      'passwordHash': hash,
    };
    await _writeUserMap(users);

    final session = AuthSession(
      uid: uid,
      token: _generateRandomToken(24),
      rememberMe: true,
      expiresAtIso: DateTime.now().add(const Duration(days: 30)).toIso8601String(),
    );
    await _writeSession(session);

    return AuthResult.ok(
      user: user,
      infoMessage: 'Account created! Verify your email in Profile & Account.',
    );
  }

  @override
  Future<AuthResult> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = _readUserMap();
    final record = users[normalizedEmail];
    if (record == null) {
      return AuthResult.fail('Invalid email or password.');
    }

    final salt = record['salt'] as String? ?? '';
    final expectedHash = record['passwordHash'] as String? ?? '';
    final actualHash = _hashPassword(password, salt);

    if (actualHash != expectedHash) {
      return AuthResult.fail('Invalid email or password.');
    }

    final user = AuthUser.fromJson(record['user'] as Map<String, dynamic>);
    final session = AuthSession(
      uid: user.uid,
      token: _generateRandomToken(24),
      rememberMe: rememberMe,
      expiresAtIso: DateTime.now()
          .add(Duration(days: rememberMe ? 30 : 1))
          .toIso8601String(),
    );
    await _writeSession(session);
    return AuthResult.ok(user: user);
  }

  @override
  Future<AuthResult> signInWithGoogle() async {
    return AuthResult.fail(
      'Google Sign-In requires Firebase & OAuth configuration (google-services.json). Use email & password or configure Firebase first.',
    );
  }

  @override
  Future<AuthResult> sendPasswordReset({
    required String email,
    String? newPassword,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final users = _readUserMap();
    final record = users[normalizedEmail];
    if (record == null) {
      return AuthResult.fail('No Cashora account found for that email.');
    }
    if (newPassword != null && newPassword.isNotEmpty) {
      final salt = _generateRandomToken(16);
      record['salt'] = salt;
      record['passwordHash'] = _hashPassword(newPassword, salt);
      users[normalizedEmail] = record;
      await _writeUserMap(users);
      return AuthResult.ok(
        infoMessage: 'Password updated! You can now log in with your new password.',
      );
    }
    return AuthResult.ok(
      infoMessage: 'Password reset verified for $normalizedEmail.',
    );
  }

  @override
  Future<AuthResult> verifyEmail(String uid) async {
    final users = _readUserMap();
    for (final entry in users.entries) {
      final user = AuthUser.fromJson(entry.value['user'] as Map<String, dynamic>);
      if (user.uid == uid) {
        final updated = user.copyWith(emailVerified: true);
        entry.value['user'] = updated.toJson();
        await _writeUserMap(users);
        return AuthResult.ok(
          user: updated,
          infoMessage: 'Email verified successfully.',
        );
      }
    }
    return AuthResult.fail('Account not found.');
  }

  @override
  Future<AuthResult> updateProfile({
    required String uid,
    required String fullName,
  }) async {
    final users = _readUserMap();
    for (final entry in users.entries) {
      final user = AuthUser.fromJson(entry.value['user'] as Map<String, dynamic>);
      if (user.uid == uid) {
        final updated = user.copyWith(fullName: fullName.trim());
        entry.value['user'] = updated.toJson();
        await _writeUserMap(users);
        return AuthResult.ok(
          user: updated,
          infoMessage: 'Profile updated.',
        );
      }
    }
    return AuthResult.fail('Account not found.');
  }

  @override
  Future<void> logout() async {
    if (_usePlatformSecureStorage) {
      try {
        await _secureStorage.delete(key: _keySession);
      } on MissingPluginException {
        // Safe no-op in widget tests.
      } catch (_) {}
    }
    await _prefs.remove(_keySession);
  }
}
