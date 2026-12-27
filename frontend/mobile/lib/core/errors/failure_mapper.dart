import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' show ClientException;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'failure.dart';

/// Sunucudaki `raise exception '<kod>'` kodlarının kullanıcı metinleri.
const _ruleMessages = <String, String>{
  'own_business_review': 'Yetkilisi olduğun işletmeyi değerlendiremezsin.',
  'image_limit_exceeded': 'Fotoğraf sınırına ulaştın.',
  'service_limit_exceeded': 'En fazla 30 hizmet ekleyebilirsin.',
  'campaigns_not_allowed': 'Bu kategoride kampanya oluşturulamıyor.',
  'business_incomplete': 'Başvuru için adres, konum ve telefon bilgilerini tamamla.',
  'invalid_status_transition': 'İşletmenin şu anki durumunda bu işlem yapılamaz.',
};

/// Supabase çağrılarını sarar: dışarıya yalnızca [Failure] çıkar.
Future<T> guard<T>(Future<T> Function() action, {Duration timeout = const Duration(seconds: 20)}) async {
  try {
    return await action().timeout(timeout);
  } on Failure {
    rethrow;
  } catch (error, stack) {
    final failure = mapError(error);
    // Yalnızca hata kodu yazılır; istek gövdesi, e-posta veya belirteç loglanmaz.
    debugPrint('Hata: $failure');
    Error.throwWithStackTrace(failure, stack);
  }
}

Failure mapError(Object error) => switch (error) {
  final Failure f => f,
  TimeoutException() ||
  SocketException() ||
  ClientException() ||
  HandshakeException() => NetworkFailure(debugInfo: error.runtimeType.toString()),
  AuthRetryableFetchException() => const NetworkFailure(debugInfo: 'auth_retryable'),
  final AuthException e => _mapAuth(e),
  final PostgrestException e => _mapPostgrest(e),
  final StorageException e => StorageFailure('Fotoğraf yüklenemedi. Lütfen tekrar dene.', 'storage ${e.statusCode}'),
  final FunctionException e => _mapFunction(e),
  _ => UnknownFailure(debugInfo: error.runtimeType.toString()),
};

Failure _mapAuth(AuthException e) => switch (e.code) {
  'invalid_credentials' => const AuthenticationFailure('E-posta veya şifre hatalı.', 'invalid_credentials'),
  'email_not_confirmed' => const AuthenticationFailure('Önce e-postana gelen bağlantıyla hesabını doğrula.'),
  'user_already_exists' ||
  'email_exists' => const ValidationFailure('Bu e-posta ile bir hesap zaten var. Giriş yapmayı dene.'),
  'weak_password' => const ValidationFailure('Şifre en az 8 karakter olmalı, harf ve rakam içermeli.'),
  'same_password' => const ValidationFailure('Yeni şifre eskisinden farklı olmalı.'),
  'over_request_rate_limit' || 'over_email_send_rate_limit' => const RateLimitFailure(),
  _ => e.statusCode == '429' ? const RateLimitFailure() : AuthenticationFailure('Giriş işlemi tamamlanamadı.', e.code),
};

Failure _mapPostgrest(PostgrestException e) {
  final rule = _ruleMessages[e.message];
  if (rule != null) return ValidationFailure(rule, debugInfo: e.message);
  return switch (e.code) {
    'P0001' when e.message == 'rate_limited' => const RateLimitFailure(),
    'P0001' when e.message == 'not_found' => const NotFoundFailure('Kayıt bulunamadı.'),
    '42501' => AuthorizationFailure(debugInfo: e.code),
    'PGRST301' || 'PGRST302' || 'PGRST303' => AuthenticationFailure('Oturumun sona erdi. Yeniden giriş yap.', e.code),
    '23505' => const ConflictFailure('Bu kayıt zaten mevcut.'),
    '23514' || '22023' || '23502' || '22P02' => ValidationFailure('Girilen bilgileri kontrol et.', debugInfo: e.code),
    _ => ServerFailure(debugInfo: 'postgrest ${e.code}'),
  };
}

Failure _mapFunction(FunctionException e) {
  final code = e.details is Map ? (e.details as Map)['code'] : null;
  return switch (e.status) {
    401 => const AuthenticationFailure(),
    422 => StorageFailure('Bu dosya geçerli bir fotoğraf değil.', '$code'),
    429 => const RateLimitFailure(),
    _ => ServerFailure(debugInfo: 'function ${e.status} $code'),
  };
}
