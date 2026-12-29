/// Authenticated Cashora user profile.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.fullName,
    required this.email,
    required this.emailVerified,
    required this.provider,
    required this.createdAtIso,
  });

  final String uid;
  final String fullName;
  final String email;
  final bool emailVerified;
  final String provider;
  final String createdAtIso;

  AuthUser copyWith({
    String? fullName,
    String? email,
    bool? emailVerified,
  }) {
    return AuthUser(
      uid: uid,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      emailVerified: emailVerified ?? this.emailVerified,
      provider: provider,
      createdAtIso: createdAtIso,
    );
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'fullName': fullName,
        'email': email,
        'emailVerified': emailVerified,
        'provider': provider,
        'createdAtIso': createdAtIso,
      };

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      uid: json['uid'] as String? ?? '',
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      emailVerified: json['emailVerified'] as bool? ?? false,
      provider: json['provider'] as String? ?? 'email',
      createdAtIso: json['createdAtIso'] as String? ?? '',
    );
  }
}

/// Active authentication session stored securely.
class AuthSession {
  const AuthSession({
    required this.uid,
    required this.token,
    required this.rememberMe,
    required this.expiresAtIso,
  });

  final String uid;
  final String token;
  final bool rememberMe;
  final String expiresAtIso;

  bool get isExpired {
    final expiry = DateTime.tryParse(expiresAtIso);
    if (expiry == null) return true;
    return DateTime.now().isAfter(expiry);
  }

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'token': token,
        'rememberMe': rememberMe,
        'expiresAtIso': expiresAtIso,
      };

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      uid: json['uid'] as String? ?? '',
      token: json['token'] as String? ?? '',
      rememberMe: json['rememberMe'] as bool? ?? false,
      expiresAtIso: json['expiresAtIso'] as String? ?? '',
    );
  }
}

/// Password strength levels for registration feedback.
enum PasswordStrength {
  weak('Weak', 0.25),
  fair('Fair', 0.5),
  good('Good', 0.75),
  strong('Strong', 1.0);

  const PasswordStrength(this.label, this.progress);

  final String label;
  final double progress;
}

/// Result wrapper returned by authentication operations.
class AuthResult {
  const AuthResult._({
    required this.success,
    this.user,
    this.errorMessage,
    this.infoMessage,
  });

  factory AuthResult.ok({AuthUser? user, String? infoMessage}) =>
      AuthResult._(success: true, user: user, infoMessage: infoMessage);

  factory AuthResult.fail(String message) =>
      AuthResult._(success: false, errorMessage: message);

  final bool success;
  final AuthUser? user;
  final String? errorMessage;
  final String? infoMessage;
}
