import 'package:bizim_orali/app/config/app_config.dart';
import 'package:bizim_orali/bootstrap.dart';
import 'package:bizim_orali/core/services/external_launcher.dart';
import 'package:bizim_orali/core/services/location_service.dart';
import 'package:bizim_orali/core/utils/geo.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const _email = 'kullanici@bizimorali.test';
const _password = 'Test1234!'; // yalnızca yerel seed kullanıcısı
const _comment = 'Uçtan uca test yorumu.';

class _FixedLocation extends LocationService {
  const _FixedLocation();
  static const point = GeoPoint(41.0390, 28.8590);
  @override
  Future<GeoPoint?> currentIfAllowed() async => point;
  @override
  Future<GeoPoint> request() async => point;
}

class _RecordingLauncher extends ExternalLauncher {
  final opened = <Uri>[];
  @override
  Future<void> open(Uri uri) async => opened.add(uri);
}

extension on WidgetTester {
  /// Gerçek ağ beklendiği için sabit süre yerine öğe görünene kadar yoklanır.
  Future<void> until(Finder finder) async {
    final end = DateTime.now().add(const Duration(seconds: 25));
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) fail('Zaman aşımı: $finder');
      await pump(const Duration(milliseconds: 100));
    }
    await pump(const Duration(milliseconds: 500));
  }

  Future<void> touch(Finder finder) async {
    await until(finder);
    await ensureVisible(finder.first);
    await pump(const Duration(milliseconds: 400));
    await tap(finder.first);
    await pump(const Duration(milliseconds: 600));
  }

  Future<void> key(String key) => touch(find.byKey(Key(key)));

  Future<void> write(String key, String text) async {
    await until(find.byKey(Key(key)));
    await enterText(find.byKey(Key(key)), text);
    await pump(const Duration(milliseconds: 500));
  }

  Future<void> scrollTo(Finder finder) async {
    final list = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down);
    await scrollUntilVisible(finder, 250, scrollable: list.last);
    await pump(const Duration(milliseconds: 400));
  }
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final config = AppConfig.fromEnvironment();
  final host = Uri.parse(config.supabaseUrl).host;
  final isLocal = const ['10.0.2.2', '127.0.0.1', 'localhost'].contains(host);
  late SupabaseClient client;

  /// Yalnızca test kullanıcısının kendi favori ve yorumlarını siler.
  Future<void> cleanUp() async {
    final user = (await client.auth.signInWithPassword(email: _email, password: _password)).user!;
    await client.from('favorites').delete().eq('user_id', user.id);
    final reviews = await client.rpc<List<dynamic>>('get_my_reviews');
    for (final r in reviews.cast<Map<String, dynamic>>()) {
      await client.rpc<void>('delete_my_review', params: {'p_review_id': r['id']});
    }
  }

  setUpAll(() async {
    if (!isLocal || config.isDemo) throw StateError('Bu test yalnızca yerel Supabase ile çalışır.');
    client = SupabaseClient(
      config.supabaseUrl,
      config.supabasePublishableKey,
      authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
    );
    await cleanUp();
    await (await SharedPreferences.getInstance()).clear();
    await const FlutterSecureStorage().deleteAll();
  });
  tearDownAll(() async {
    if (isLocal && !config.isDemo) await cleanUp();
  });

  testWidgets('Bayburt, İstanbul, Oto Servis, en yakın, detay, favori, yorum, yol tarifi', (tester) async {
    final launcher = _RecordingLauncher();
    await bootstrap(
      overrides: [
        locationServiceProvider.overrideWithValue(const _FixedLocation()),
        externalLauncherProvider.overrideWithValue(launcher),
      ],
    );
    for (var i = 0; i < 3; i++) {
      await tester.key('onboarding_next');
    }

    await tester.key('hometown_city');
    await tester.write('picker_search', 'bayburt');
    await tester.touch(find.widgetWithText(ListTile, 'Bayburt'));
    await tester.key('residence_city');
    await tester.write('picker_search', 'istanbul');
    await tester.touch(find.widgetWithText(ListTile, 'İstanbul'));
    await tester.key('places_save');

    await tester.until(find.text('Bayburtlu işletmeler'));
    await tester.until(find.text('Bayburtlu'));

    // Şeritler yüklenirken sayfa kayar; yerleşim durulunca dokun.
    await tester.pump(const Duration(seconds: 3));
    await tester.touch(find.byKey(const Key('category_otomotiv')));
    // Konum bilindiği için liste kendiliğinden en yakına göre sıralanır.
    await tester.until(find.text('En yakın'));
    await tester.until(find.textContaining('sonuç'));

    // Sunucunun söylediği en yakın işletme listede ilk sırada olmalı.
    final expected = await client.rpc<List<dynamic>>(
      'search_businesses',
      params: {
        'p_latitude': _FixedLocation.point.latitude,
        'p_longitude': _FixedLocation.point.longitude,
        'p_city_id': 34,
        'p_hometown_city_id': 69,
        'p_category_id': (await client.from('categories').select('id').eq('slug', 'otomotiv').single())['id'],
        'p_sort_by': 'nearest',
        'p_limit': 5,
      },
    );
    final id = (expected.first as Map)['id'] as String;
    await tester.until(find.byKey(Key('business_$id')));
    final first = find.byWidgetPredicate((w) => w.key is ValueKey<String> && '${w.key}'.contains('business_')).first;
    expect(tester.widget(first).key, Key('business_$id'));

    await tester.key('business_$id');
    await tester.until(find.text('Hizmetler'));

    await tester.key('favorite_$id');
    await tester.write('email', _email);
    await tester.write('password', _password);
    await tester.key('login_submit');
    await tester.until(find.byKey(const Key('directions')));
    await tester.key('directions');
    expect(launcher.opened.single.host, 'www.google.com');

    await tester.scrollTo(find.byKey(const Key('write_review')));
    await tester.key('write_review');
    await tester.key('star_5');
    await tester.write('review_comment', _comment);
    await tester.key('review_submit');
    await tester.until(find.text(_comment));

    // Ekrana değil veritabanına bakarak kanıtla.
    final favorites = await client.rpc<List<dynamic>>('get_my_favorites');
    expect(favorites.map((r) => (r as Map)['id']), contains(id));
    final reviews = await client.rpc<List<dynamic>>('get_my_reviews');
    expect(reviews.map((r) => (r as Map)['comment']), contains(_comment));
  });
}
