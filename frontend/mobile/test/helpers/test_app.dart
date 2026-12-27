import 'package:bizim_orali/app/app.dart';
import 'package:bizim_orali/app/config/app_config.dart';
import 'package:bizim_orali/app/providers.dart';
import 'package:bizim_orali/core/demo/demo_store.dart';
import 'package:bizim_orali/core/errors/failure.dart';
import 'package:bizim_orali/core/services/external_launcher.dart';
import 'package:bizim_orali/core/services/location_service.dart';
import 'package:bizim_orali/core/storage/local_store.dart';
import 'package:bizim_orali/core/utils/geo.dart';
import 'package:bizim_orali/features/map/domain/map_service.dart';
import 'package:bizim_orali/features/map/presentation/map_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// İstanbul/Bağcılar. Seed verisindeki Bayburtlu işletmelerin ortasında.
const testLocation = GeoPoint(41.0390, 28.8590);

/// Cihazda yerleri seçilmiş, tanıtımı geçmiş kullanıcı.
const readyPrefs = {
  'onboarding_done': true,
  'places_done': true,
  'hometown': '{"c":69,"cn":"Bayburt","d":null,"dn":null}',
  'residence': '{"c":34,"cn":"İstanbul","d":null,"dn":null}',
};

class FakeLocationService extends LocationService {
  FakeLocationService({this.point, this.known = false});
  final GeoPoint? point;

  /// true ise izin önceden verilmiştir.
  final bool known;

  @override
  Future<GeoPoint?> currentIfAllowed() async => known ? point : null;
  @override
  Future<GeoPoint> request() async => point ?? (throw const LocationFailure());
}

class FakeLauncher extends ExternalLauncher {
  final opened = <Uri>[];
  @override
  Future<void> open(Uri uri) async => opened.add(uri);
}

/// Haritayı çizmez; işaretçileri düğme olarak gösterir, komutları kaydeder.
class FakeMapService implements MapService, MapCommands {
  MapViewOptions? options;
  final moves = <GeoPoint>[];
  static const istanbul = GeoBounds(40.8, 28.5, 41.3, 29.4);

  @override
  bool get isAvailable => true;
  @override
  Widget build(MapViewOptions options) {
    this.options = options;
    return _FakeMap(this, options);
  }

  @override
  Future<void> moveTo(GeoPoint point, {double? zoom}) async => moves.add(point);
  @override
  Future<void> fit(List<GeoPoint> points) async {}
  @override
  Future<void> zoomBy(double delta) async {}
}

class _FakeMap extends StatefulWidget {
  const _FakeMap(this.service, this.options);
  final FakeMapService service;
  final MapViewOptions options;

  @override
  State<_FakeMap> createState() => _FakeMapState();
}

class _FakeMapState extends State<_FakeMap> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      widget.options.onReady?.call(widget.service);
      widget.options.onIdle?.call(FakeMapService.istanbul, widget.options.center);
    });
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Color(0xFFDDE5E2));
}

class TestApp {
  TestApp(this.db, this.map, this.launcher, this.store);
  final DemoStore db;
  final FakeMapService map;
  final FakeLauncher launcher;
  final LocalStore store;
}

/// Uygulamanın tamamını demo verisiyle açar. Ağ, konum, harita ve dış uygulamalar sahtedir.
Future<TestApp> pumpApp(
  WidgetTester tester, {
  Map<String, Object> prefs = readyPrefs,
  LocationService? location,
  List<Override> overrides = const [],
  bool signedIn = false,
  Size size = const Size(400, 860),
  double textScale = 1,
  void Function(DemoStore db)? prepare,
}) async {
  tester.view
    ..physicalSize = size * 3
    ..devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearTextScaleFactorTestValue();
  });
  SharedPreferences.setMockInitialValues(prefs);
  final db = DemoStore()..signedIn = signedIn;
  late LocalStore store;
  // Büyük JSON'lar isolate'te çözülür; sahte zaman içinde tamamlanmaz.
  await tester.runAsync(() async {
    await initializeDateFormatting('tr_TR');
    store = LocalStore(await SharedPreferences.getInstance());
    await db.ready();
    prepare?.call(db);
    // Test yazı tipi her harfi kare çizer ve sahte taşma üretir; gerçek yazı tipi yüklenir.
    final font = FontLoader('Manrope')..addFont(rootBundle.load('assets/fonts/Manrope.ttf'));
    await font.load();
  });
  final map = FakeMapService();
  final launcher = FakeLauncher();
  await tester.pumpWidget(
    ProviderScope(
      retry: (_, _) => null,
      overrides: [
        appConfigProvider.overrideWithValue(const AppConfig(mode: AppMode.demo)),
        localStoreProvider.overrideWithValue(store),
        demoStoreProvider.overrideWithValue(db),
        locationServiceProvider.overrideWithValue(location ?? FakeLocationService(point: testLocation, known: true)),
        externalLauncherProvider.overrideWithValue(launcher),
        mapServiceProvider.overrideWithValue(map),
        ...overrides,
      ],
      child: const BizimOraliApp(),
    ),
  );
  await tester.pumpAndSettle();
  return TestApp(db, map, launcher, store);
}

extension Steps on WidgetTester {
  Future<void> tapOn(Finder finder) async {
    await ensureVisible(finder.first);
    await pumpAndSettle();
    await tap(finder.first);
    await pumpAndSettle();
  }

  Future<void> pressText(String text) => tapOn(find.text(text));
  Future<void> pressKey(String key) => tapOn(find.byKey(Key(key)));

  Future<void> scrollTo(Finder finder) async {
    final list = find.byWidgetPredicate((w) => w is Scrollable && (w.axisDirection == AxisDirection.down));
    await scrollUntilVisible(finder, 200, scrollable: list.last);
    await pumpAndSettle();
  }

  Future<void> signInDemo() async {
    await enterText(find.byKey(const Key('email')), 'demo@bizimorali.test');
    await enterText(find.byKey(const Key('password')), 'Demo1234');
    await pressKey('login_submit');
  }
}
