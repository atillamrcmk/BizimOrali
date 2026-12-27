import 'dart:async';
import 'dart:io';

import 'package:bizim_orali/app/config/app_config.dart';
import 'package:bizim_orali/core/errors/failure.dart';
import 'package:bizim_orali/core/errors/failure_mapper.dart';
import 'package:bizim_orali/core/services/external_launcher.dart';
import 'package:bizim_orali/core/utils/formatters.dart';
import 'package:bizim_orali/core/utils/geo.dart';
import 'package:bizim_orali/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  group('hata eşleme', () {
    test('ağ hataları NetworkFailure olur', () {
      expect(mapError(const SocketException('x')), isA<NetworkFailure>());
      expect(mapError(TimeoutException('x')), isA<NetworkFailure>());
    });
    test('sunucu kuralları kullanıcı diline çevrilir', () {
      final f = mapError(const PostgrestException(message: 'own_business_review', code: 'P0001'));
      expect(f, isA<ValidationFailure>());
      expect(f.message, contains('Yetkilisi olduğun'));
    });
    test('yetki, çakışma ve hız sınırı ayrılır', () {
      expect(mapError(const PostgrestException(message: 'x', code: '42501')), isA<AuthorizationFailure>());
      expect(mapError(const PostgrestException(message: 'x', code: '23505')), isA<ConflictFailure>());
      expect(mapError(const PostgrestException(message: 'rate_limited', code: 'P0001')), isA<RateLimitFailure>());
    });
    test('teknik ayrıntı kullanıcı metnine sızmaz', () {
      final f = mapError(const PostgrestException(message: 'relation "secret_table" does not exist', code: '42P01'));
      expect(f.message, isNot(contains('secret_table')));
      expect(failureMessage(StateError('iç hata')), isNot(contains('iç hata')));
    });
    test('guard yalnızca Failure fırlatır', () async {
      await expectLater(guard(() async => throw const FormatException('x')), throwsA(isA<UnknownFailure>()));
      await expectLater(
        guard(() => Completer<void>().future, timeout: const Duration(milliseconds: 5)),
        throwsA(isA<NetworkFailure>()),
      );
    });
  });

  group('yapılandırma', () {
    test('bağlı modda eksik ayar demo moda düşmez, hata verir', () {
      expect(const AppConfig(mode: AppMode.connected).problem, isNotNull);
    });
    test('gizli anahtar reddedilir', () {
      const c = AppConfig(mode: AppMode.connected, supabaseUrl: 'https://x', supabasePublishableKey: 'sb_secret_x');
      expect(c.problem, contains('gizli anahtar'));
    });
  });

  group('biçimleme', () {
    test('Türkçe arama sadeleştirmesi', () {
      expect(normalizeTr('ÇANAKKALE İĞDIR'), 'canakkale igdir');
    });
    test('hemşehri ekleri ünlü uyumuna uyar', () {
      expect(['Bayburt', 'Rize', 'Sivas', 'Iğdır', 'Gümüşhane', 'Artvin'].map(hometownAdjective), [
        'Bayburtlu',
        'Rizeli',
        'Sivaslı',
        'Iğdırlı',
        'Gümüşhaneli',
        'Artvinli',
      ]);
    });
    test('mesafe ve fiyat', () {
      expect(formatDistance(384), '380 m');
      expect(formatDistance(6240), '6,2 km');
      expect(formatDistance(12400), '12 km');
      expect(formatPriceRange(1500, 3500), '1.500 – 3.500 ₺');
      expect(formatPriceRange(null, null), isNull);
    });
  });

  group('doğrulama', () {
    test('telefon E.164 biçimine çevrilir', () {
      for (final v in ['0555 000 00 00', '5550000000', '+90 555 000 00 00', '0090 555 0000000']) {
        expect(normalizePhone(v), '+905550000000', reason: v);
      }
      expect(normalizePhone('123'), isNull);
    });
    test('şifre harf ve rakam ister', () {
      expect(Validators.password('abcdefgh'), isNotNull);
      expect(Validators.password('abcd1234'), isNull);
    });
  });

  test('mesafe haversine ile hesaplanır', () {
    final m = const GeoPoint(41.0082, 28.9784).distanceTo(const GeoPoint(40.2552, 40.2249));
    expect(m / 1000, closeTo(946, 10)); // İstanbul – Bayburt
  });

  group('dış bağlantılar', () {
    test('yol tarifi anahtarsız evrensel bağlantıdır', () {
      final uri = ExternalLauncher.directionsUri(41.1, 28.9);
      expect(uri.toString(), 'https://www.google.com/maps/dir/?api=1&destination=41.1%2C28.9');
    });
    test('izin verilmeyen şema açılmaz', () {
      expect(const ExternalLauncher().open(Uri.parse('javascript:alert(1)')), throwsA(isA<ValidationFailure>()));
    });
  });
}
