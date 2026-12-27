class AuthUser {
  const AuthUser({required this.id, required this.email});
  final String id;
  final String email;
}

enum SignUpResult { signedIn, confirmationEmailSent }

abstract interface class AuthRepository {
  AuthUser? get currentUser;

  /// Oturum değişimlerini yayar (açılış, kapanış, süre dolumu).
  Stream<AuthUser?> get changes;

  /// Şifre sıfırlama bağlantısıyla dönüldüğünde olay yayar.
  Stream<void> get passwordRecovery;

  Future<void> signIn(String email, String password);
  Future<SignUpResult> signUp(String email, String password, String displayName);
  Future<void> signInWithGoogle();
  Future<void> sendPasswordReset(String email);
  Future<void> updatePassword(String password);
  Future<void> signOut();
  Future<void> deleteAccount();
}
