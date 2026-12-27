import 'dart:async';

import 'package:bizim_orali/app/providers.dart';
import 'package:bizim_orali/core/demo/demo_repositories.dart';
import 'package:bizim_orali/core/demo/demo_store.dart';
import 'package:bizim_orali/core/errors/failure.dart';
import 'package:bizim_orali/core/utils/geo.dart';
import 'package:bizim_orali/features/business/domain/business.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

class OfflineBusinessRepository implements BusinessRepository {
  OfflineBusinessRepository(this.online);
  final BusinessRepository online;
  bool offline = true;

  @override
  Future<BusinessPage> search(BusinessQuery q, {String? cursor, int limit = 20}) =>
      offline ? Future.error(const NetworkFailure()) : online.search(q, cursor: cursor, limit: limit);
  @override
  Future<List<BusinessSummary>> inBounds(
    GeoBounds b, {
    String? categoryId,
    int? hometownCityId,
    GeoPoint? origin,
    double? radiusMeters,
  }) => Future.error(const NetworkFailure());
  @override
  Future<BusinessDetail> details(String id, {GeoPoint? origin}) => Future.error(const NetworkFailure());
  @override
  List<BusinessSummary> recentlyViewed() => const [];
  @override
  Future<void> track(String id, BusinessEvent event) async {}
}

/// Sıfırlama bağlantısını taklit eder: oturum açılması ve kurtarma olayı aynı anda gelir.
class RecoveryAuthRepository extends DemoAuthRepository {
  RecoveryAuthRepository(super.db);
  final recovery = StreamController<void>.broadcast(sync: true);
  @override
  Stream<void> get passwordRecovery => recovery.stream;
}

BusinessSummary bayburtGarage(DemoStore db) => db.businesses.values
    .map((d) => d.summary)
    .firstWhere((b) => b.hometownCity == 'Bayburt' && b.categoryName == 'Oto Servis' && b.city == 'İstanbul');

void main() {
  testWidgets('ilk açılış: tanıtım, memleket ve şehir seçimi ana sayfaya ulaşır', (tester) async {
    final app = await pumpApp(tester, prefs: {});
    for (var i = 0; i < 3; i++) {
      await tester.pressKey('onboarding_next');
    }
    expect(find.text('Memleketin neresi?'), findsOneWidget);

    await tester.pressKey('hometown_city');
    await tester.enterText(find.byKey(const Key('picker_search')), 'BAYB');
    await tester.pumpAndSettle();
    await tester.pressText('Bayburt');
    await tester.pressKey('residence_city');
    await tester.enterText(find.byKey(const Key('picker_search')), 'istanbul');
    await tester.pumpAndSettle();
    await tester.pressText('İstanbul');
    await tester.pressText('Devam et');

    expect(find.text('Bayburtlu işletmeler'), findsOneWidget);
    expect(app.store.getBool('places_done'), isTrue);
  });

  testWidgets('memleket ve şehir boş geçilebilir', (tester) async {
    await pumpApp(tester, prefs: {'onboarding_done': true});
    await tester.pressText('Şimdilik geç');
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('ana sayfa yalnızca Bayburtlu işletmeleri hemşehri şeridinde gösterir', (tester) async {
    final app = await pumpApp(tester);
    expect(find.text('Yakındaki hemşehrilerin'), findsOneWidget);
    expect(app.db.businesses.values.any((d) => d.summary.hometownCity != 'Bayburt'), isTrue);
    expect(find.text('Bayburtlu'), findsWidgets);
  });

  testWidgets('ana akış: kategori, en yakın, detay, favori, yorum, yol tarifi', (tester) async {
    final app = await pumpApp(tester);
    await tester.pressText('Oto Servis');
    final target = bayburtGarage(app.db);
    await tester.scrollTo(find.byKey(Key('business_${target.id}')));
    await tester.pressKey('business_${target.id}');
    expect(find.text(target.name), findsWidgets);
    expect(find.text('Hizmetler'), findsOneWidget);

    // Misafir favori eklemek isteyince girişe yönlenir, giriş sonrası işlem tamamlanır.
    await tester.pressKey('favorite_${target.id}');
    expect(find.text('Hoş geldin'), findsOneWidget);
    await tester.signInDemo();
    expect(app.db.favorites, [target.id]);

    await tester.pressKey('directions');
    expect(app.launcher.opened.single.host, 'www.google.com');

    final before = app.db.businesses[target.id]!.summary.reviewCount;
    await tester.scrollTo(find.byKey(const Key('write_review')));
    await tester.pressKey('write_review');
    await tester.pressText('Yorumu yayınla');
    expect(find.text('Önce yıldız seçerek puan ver.'), findsOneWidget);
    await tester.pressKey('star_5');
    await tester.enterText(find.byKey(const Key('review_comment')), 'İşini düzgün yaptı.');
    await tester.pressKey('review_submit');
    expect(app.db.businesses[target.id]!.summary.reviewCount, before + 1);
    expect(find.text('İşini düzgün yaptı.'), findsOneWidget);
  });

  testWidgets('test kaydında arama ve WhatsApp kapalıdır', (tester) async {
    final app = await pumpApp(tester);
    await tester.pressText('Oto Servis');
    final target = bayburtGarage(app.db);
    await tester.scrollTo(find.byKey(Key('business_${target.id}')));
    await tester.pressKey('business_${target.id}');
    await tester.tap(find.text('Ara'));
    await tester.tap(find.text('WhatsApp'));
    await tester.pumpAndSettle();
    expect(app.launcher.opened, isEmpty);
    expect(find.textContaining('Bu bir test kaydıdır'), findsOneWidget);
  });

  testWidgets('arama: sonuç, boş sonuç ve filtre', (tester) async {
    await pumpApp(tester);
    await tester.pressText('Ne arıyorsun?');
    final field = find.byType(TextField).first;
    await tester.enterText(field, 'nakliyat');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nakliyat'), findsWidgets);

    await tester.enterText(field, 'zzzyok');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nakliyat ·'), findsNothing);

    await tester.enterText(field, 'oto');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await tester.tapOn(find.textContaining('Filtrele'));
    await tester.scrollTo(find.text('Doğrulanmış işletme'));
    await tester.pressText('Doğrulanmış işletme');
    await tester.pressKey('filter_apply');
    // Yaşanan şehir de etkin filtre sayılır.
    expect(find.text('Filtrele (2)'), findsOneWidget);
  });

  testWidgets('bağlantı yoksa mesaj ve tekrar dene; sahte veri gösterilmez', (tester) async {
    late OfflineBusinessRepository repo;
    await pumpApp(
      tester,
      overrides: [
        businessRepositoryProvider.overrideWith((ref) {
          return repo = OfflineBusinessRepository(DemoBusinessRepository(ref.watch(demoStoreProvider)));
        }),
      ],
    );
    await tester.pressText('Oto Servis');
    expect(find.text('Bağlantı yok'), findsOneWidget);
    expect(find.byWidgetPredicate((w) => '${w.key}'.contains('business_')), findsNothing);
    repo.offline = false;
    await tester.pressText('Tekrar dene');
    expect(find.text('Bağlantı yok'), findsNothing);
    expect(find.textContaining('sonuç'), findsOneWidget);
  });

  testWidgets('konum reddedilirse en yakın sıralama açıklama gösterir, liste kalır', (tester) async {
    await pumpApp(tester, location: FakeLocationService());
    await tester.pressText('Oto Servis');
    await tester.pressText('Önerilen');
    await tester.pressText('En yakın');
    expect(find.textContaining('Konum izni verilmedi'), findsOneWidget);
    expect(find.text('Önerilen'), findsOneWidget);
    expect(find.textContaining('sonuç'), findsOneWidget);
  });

  testWidgets('konum bilinince sonuçlarda mesafe yazar', (tester) async {
    await pumpApp(tester);
    await tester.pressText('Oto Servis');
    expect(find.textContaining(RegExp(r'· \d.* (km|m) ·')), findsWidgets);
  });

  testWidgets('harita: işaretçi özet kartını açar, konuma döner', (tester) async {
    final app = await pumpApp(tester);
    await tester.pressText('Harita');
    final options = app.map.options!;
    expect(options.markers, isNotEmpty);
    options.onMarkerTap!(options.markers.first.id);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('map_selected_card')), findsOneWidget);
    expect(app.map.options!.selectedId, options.markers.first.id);
    await tester.tapOn(find.byTooltip('Konumuma dön'));
    expect(app.map.moves.single, testLocation);
    await tester.pressText('Yol tarifi');
    expect(app.launcher.opened, hasLength(1));
  });

  testWidgets('sekmeler arasında geçince sayfa durumu korunur', (tester) async {
    await pumpApp(tester);
    await tester.scrollTo(find.text('Öne çıkan işletmeler'));
    final before = tester.getTopLeft(find.text('Öne çıkan işletmeler')).dy;
    await tester.pressText('Profil');
    await tester.pressText('Keşfet');
    expect(tester.getTopLeft(find.text('Öne çıkan işletmeler')).dy, before);
  });

  testWidgets('favoriler: misafir girişe yönlenir, boş liste, çıkış', (tester) async {
    final app = await pumpApp(tester);
    await tester.pressText('Favoriler');
    expect(find.text('Favorilerini kaydet'), findsOneWidget);
    await tester.pressText('Giriş yap');
    await tester.signInDemo();
    expect(find.text('Henüz favorin yok'), findsOneWidget);

    await tester.pressText('Profil');
    await tester.tapOn(find.text('Çıkış yap'));
    await tester.tapOn(find.text('Çıkış yap').last);
    expect(app.db.signedIn, isFalse);
  });

  testWidgets('favori listesinden kaldırılan işletme listeden düşer', (tester) async {
    late List<BusinessSummary> two;
    final app = await pumpApp(
      tester,
      signedIn: true,
      prepare: (db) {
        two = {for (final d in db.businesses.values) d.summary.categoryName: d.summary}.values.take(2).toList();
        db.favorites.addAll(two.map((b) => b.id));
      },
    );
    await tester.pressText('Favoriler');
    await tester.tapOn(find.widgetWithText(ChoiceChip, two.first.categoryName));
    expect(find.byKey(Key('business_${two.last.id}')), findsNothing);
    await tester.pressKey('favorite_${two.first.id}');
    expect(find.byKey(Key('business_${two.first.id}')), findsNothing);
    expect(app.db.favorites, [two.last.id]);
  });

  testWidgets('giriş formu geçersiz e-postayı göndermeden uyarır', (tester) async {
    final app = await pumpApp(tester);
    await tester.pressText('Profil');
    await tester.pressText('Giriş yap veya kayıt ol');
    await tester.enterText(find.byKey(const Key('email')), 'yanlis');
    await tester.pressKey('login_submit');
    expect(find.text('Geçerli bir e-posta gir.'), findsOneWidget);
    expect(app.db.signedIn, isFalse);
  });

  testWidgets('şifre bağlantısı giriş ekranı açıkken de yeni şifre ekranına götürür', (tester) async {
    late RecoveryAuthRepository auth;
    await pumpApp(
      tester,
      overrides: [
        authRepositoryProvider.overrideWith((ref) => auth = RecoveryAuthRepository(ref.watch(demoStoreProvider))),
      ],
    );
    await tester.pressText('Profil');
    await tester.pressText('Giriş yap veya kayıt ol');
    auth.recovery.add(null);
    await auth.signIn('demo@bizimorali.test', 'Demo1234');
    await tester.pumpAndSettle();
    expect(find.text('Yeni şifre'), findsWidgets);
  });

  testWidgets('kendi yorumunu siler', (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    final target = bayburtGarage(app.db);
    await tester.runAsync(
      () => DemoReviewRepository(app.db).save(businessId: target.id, rating: 3, comment: 'Silinecek yorum'),
    );
    await tester.pressText('Profil');
    await tester.pressText('Yorumlarım');
    expect(find.text('Silinecek yorum'), findsOneWidget);
    await tester.pressText('Sil');
    await tester.tapOn(find.text('Sil').last);
    expect(find.text('Henüz yorum yazmadın'), findsOneWidget);
  });

  testWidgets('işletme başvurusu taslak olarak kaydedilir, eksikler bildirilir ve gönderilir', (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    await tester.pressText('Profil');
    await tester.pressText('İşletme ekle');
    await tester.pressKey('form_next');
    expect(find.text('İşletme adı en az 2 karakter olmalı.'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('form_name')), 'Deneme Tesisat');
    await tester.pressKey('form_category');
    await tester.enterText(find.byKey(const Key('picker_search')), 'tesisat');
    await tester.pumpAndSettle();
    await tester.tapOn(find.widgetWithText(ListTile, 'Su Tesisatı'));
    await tester.pressKey('form_next');
    expect(app.db.managed.values.single.name, 'Deneme Tesisat', reason: 'ilk adımda taslak oluşur');

    await tester.pressKey('form_next'); // memleket
    await tester.pressKey('form_next');
    expect(find.text('İlçeyi seç.'), findsOneWidget);
    await tester.pressKey('form_place_district');
    await tester.enterText(find.byKey(const Key('picker_search')), 'bagcilar');
    await tester.pumpAndSettle();
    await tester.pressText('Bağcılar');
    await tester.enterText(find.widgetWithText(TextFormField, 'Açık adres'), 'Test Sokak No 5');
    await tester.pressKey('form_location');
    await tester.pressText('Bu konumu kullan');
    await tester.pressKey('form_next');
    await tester.enterText(find.byKey(const Key('form_phone')), '12');
    await tester.pressKey('form_next');
    expect(find.textContaining('Geçerli bir telefon gir'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('form_phone')), '0555 000 00 00');
    for (var i = 0; i < 4; i++) {
      await tester.pressKey('form_next');
    }
    await tester.pressKey('form_submit');
    expect(app.db.managed.values.single.status.label, 'İncelemede');
    expect(find.text('İncelemede'), findsOneWidget);
  });

  testWidgets('koyu tema seçimi kalıcıdır', (tester) async {
    final app = await pumpApp(tester);
    await tester.pressText('Profil');
    await tester.pressText('Ayarlar');
    await tester.pressText('Koyu');
    expect(app.store.getString('theme'), 'dark');
    expect(Theme.of(tester.element(find.text('Görünüm'))).brightness, Brightness.dark);
  });

  testWidgets('hesap silme onay ister', (tester) async {
    final app = await pumpApp(tester, signedIn: true);
    await tester.pressText('Profil');
    await tester.pressText('Ayarlar');
    await tester.pressKey('delete_account');
    await tester.pressText('Vazgeç');
    expect(app.db.signedIn, isTrue);
    await tester.pressKey('delete_account');
    await tester.tapOn(find.text('Hesabımı sil').last);
    expect(app.db.signedIn, isFalse);
  });

  // Taşma (overflow) hatası testin kendisini düşürür.
  for (final (name, size, scale) in [
    ('küçük telefon', const Size(320, 568), 1.0),
    ('küçük telefon, büyük yazı', const Size(360, 640), 1.6),
    ('tablet', const Size(800, 1280), 1.0),
  ]) {
    testWidgets('ekranlar taşmadan çizilir: $name', (tester) async {
      final app = await pumpApp(
        tester,
        size: size,
        textScale: scale,
        signedIn: true,
        prepare: (db) => db.favorites.add(bayburtGarage(db).id),
      );
      final target = bayburtGarage(app.db);
      await tester.scrollTo(find.text('Öne çıkan işletmeler'));
      await tester.tapOn(find.byType(NavigationDestination).at(1));
      app.map.options!.onMarkerTap!(app.map.options!.markers.first.id);
      await tester.pumpAndSettle();
      await tester.tapOn(find.byType(NavigationDestination).at(2));
      await tester.pressKey('business_${target.id}');
      await tester.scrollTo(find.text('İşletmeyi bildir'));
      await tester.tapOn(find.byTooltip('Geri'));
      await tester.tapOn(find.byType(NavigationDestination).at(3));
      await tester.scrollTo(find.text('Ayarlar'));
      await tester.pressText('Ayarlar');
      await tester.scrollTo(find.byKey(const Key('delete_account')));
    });
  }

  testWidgets('temel erişilebilirlik kuralları sağlanır', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    semantics.dispose();
  });
}
