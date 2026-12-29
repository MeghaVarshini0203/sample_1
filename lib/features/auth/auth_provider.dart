import 'package:material_ui/material_ui.dart';
import '../../core/storage/local_storage_service.dart';
import 'auth_gateway.dart';
import 'auth_models.dart';

/// Reactive authentication state manager coordinating session lifecycle
/// and account-scoped learning progress.
class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required AuthGateway gateway,
    required LocalStorageService storage,
  }) : this._internal(gateway, storage);

  AuthProvider._internal(this._gateway, this._storage);

  final AuthGateway _gateway;
  final LocalStorageService _storage;

  AuthUser? _currentUser;
  bool _isLoading = false;
  bool _initialized = false;

  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  bool get initialized => _initialized;

  Future<void> restoreSession() async {
    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await _gateway.restoreSession();
      await _storage.setActiveUserScope(_currentUser?.uid);
    } finally {
      _isLoading = false;
      _initialized = true;
      notifyListeners();
    }
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _gateway.register(
        fullName: fullName,
        email: email,
        password: password,
      );
      if (result.success && result.user != null) {
        _currentUser = result.user;
        await _storage.setActiveUserScope(_currentUser!.uid);
      }
      return result;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
    required bool rememberMe,
  }) async {
    _isLoading = true;
    notifyListeners();
    try {
      final result = await _gateway.login(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );
      if (result.success && result.user != null) {
        _currentUser = result.user;
        await _storage.setActiveUserScope(_currentUser!.uid);
      }
      return result;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<AuthResult> signInWithGoogle() => _gateway.signInWithGoogle();

  Future<AuthResult> resetPassword({
    required String email,
    String? newPassword,
  }) {
    return _gateway.sendPasswordReset(email: email, newPassword: newPassword);
  }

  Future<AuthResult> verifyEmail() async {
    final user = _currentUser;
    if (user == null) return AuthResult.fail('Not signed in.');
    final result = await _gateway.verifyEmail(user.uid);
    if (result.success && result.user != null) {
      _currentUser = result.user;
      notifyListeners();
    }
    return result;
  }

  Future<AuthResult> updateProfile(String fullName) async {
    final user = _currentUser;
    if (user == null) return AuthResult.fail('Not signed in.');
    final result = await _gateway.updateProfile(
      uid: user.uid,
      fullName: fullName,
    );
    if (result.success && result.user != null) {
      _currentUser = result.user;
      notifyListeners();
    }
    return result;
  }

  Future<void> logout() async {
    await _gateway.logout();
    _currentUser = null;
    await _storage.setActiveUserScope(null);
    notifyListeners();
  }
}
