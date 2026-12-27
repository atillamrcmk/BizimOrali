import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import '../../../app/config/app_config.dart';
import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_mapper.dart';
import '../domain/auth.dart';

class SupabaseAuthRepository implements AuthRepository {
  SupabaseAuthRepository(this._client);
  final SupabaseClient _client;

  AuthUser? _map(User? user) => user == null ? null : AuthUser(id: user.id, email: user.email ?? '');

  @override
  AuthUser? get currentUser => _map(_client.auth.currentUser);

  @override
  Stream<AuthUser?> get changes => _client.auth.onAuthStateChange.map((s) => _map(s.session?.user));

  @override
  Stream<void> get passwordRecovery =>
      _client.auth.onAuthStateChange.where((s) => s.event == AuthChangeEvent.passwordRecovery);

  @override
  Future<void> signIn(String email, String password) =>
      guard(() => _client.auth.signInWithPassword(email: email.trim(), password: password));

  @override
  Future<SignUpResult> signUp(String email, String password, String displayName) => guard(() async {
    final res = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'display_name': displayName.trim()},
      emailRedirectTo: AppConfig.authCallbackUrl,
    );
    return res.session == null ? SignUpResult.confirmationEmailSent : SignUpResult.signedIn;
  });

  @override
  Future<void> signInWithGoogle() => guard(() async {
    final opened = await _client.auth.signInWithOAuth(OAuthProvider.google, redirectTo: AppConfig.authCallbackUrl);
    if (!opened) throw const AuthenticationFailure('Google giriş sayfası açılamadı.');
  });

  @override
  Future<void> sendPasswordReset(String email) =>
      guard(() => _client.auth.resetPasswordForEmail(email.trim(), redirectTo: AppConfig.authCallbackUrl));

  @override
  Future<void> updatePassword(String password) =>
      guard(() => _client.auth.updateUser(UserAttributes(password: password)));

  @override
  Future<void> signOut() async {
    try {
      await guard(() => _client.auth.signOut());
    } on NetworkFailure {
      // Yerel oturum silindi; sunucudaki belirteç süresi dolunca geçersizleşir.
    }
  }

  @override
  Future<void> deleteAccount() => guard(() async {
    await _client.functions.invoke('delete-account', body: {'confirm': true});
    await _client.auth.signOut(scope: SignOutScope.local);
  }, timeout: const Duration(seconds: 60));
}
