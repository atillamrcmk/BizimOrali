import 'dart:async';

import 'package:bizim_orali/app/config/app_config.dart';
import 'package:bizim_orali/app/providers.dart';
import 'package:bizim_orali/core/errors/failure.dart';
import 'package:bizim_orali/core/services/location_service.dart';
import 'package:bizim_orali/core/storage/local_store.dart';
import 'package:bizim_orali/core/utils/geo.dart';
import 'package:bizim_orali/features/business/domain/business.dart';
import 'package:bizim_orali/features/favorites/domain/favorite_repository.dart';
import 'package:bizim_orali/features/favorites/presentation/favorites_controller.dart';
import 'package:bizim_orali/features/map/presentation/map_controller.dart';
import 'package:bizim_orali/features/search/domain/search_filters.dart';
import 'package:bizim_orali/features/search/presentation/search_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../helpers/test_app.dart';

BusinessSummary business(String id) => BusinessSummary(
  id: id,
  name: id,
  categoryId: 'c',
  categoryName: 'Kategori',
  categoryIcon: 'car',
  categoryColor: 'blue',
  city: 'İstanbul',
  district: 'Bağcılar',
  latitude: 41,
  longitude: 28.8,
  averageRating: 4,
  reviewCount: 1,
);

/// Cevapların sırasını testin belirlediği depo.
class ManualBusinessRepository implements BusinessRepository {
  final searches = <(BusinessQuery, Completer<BusinessPage>)>[];
  final bounds = <Completer<List<BusinessSummary>>>[];

  @override
  Future<BusinessPage> search(BusinessQuery query, {String? cursor, int limit = 20}) {
    final c = Completer<BusinessPage>();
    searches.add((query, c));
    return c.future;
  }

  @override
  Future<List<BusinessSummary>> inBounds(
    GeoBounds b, {
    String? categoryId,
    int? hometownCityId,
    GeoPoint? origin,
    double? radiusMeters,
  }) {
    final c = Completer<List<BusinessSummary>>();
    bounds.add(c);
    return c.future;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FailingFavorites implements FavoriteRepository {
  @override
  Future<List<BusinessSummary>> list() async => [business('a')];
  @override
  Future<void> add(String id) async => throw const NetworkFailure();
  @override
  Future<void> remove(String id) async => throw const NetworkFailure();
}

void main() {
  late ManualBusinessRepository repo;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    repo = ManualBusinessRepository();
    container = ProviderContainer(
      retry: (_, _) => null,
      overrides: [
        appConfigProvider.overrideWithValue(const AppConfig(mode: AppMode.demo)),
        localStoreProvider.overrideWithValue(LocalStore(await SharedPreferences.getInstance())),
        locationServiceProvider.overrideWithValue(FakeLocationService()),
        businessRepositoryProvider.overrideWithValue(repo),
        favoriteRepositoryProvider.overrideWithValue(FailingFavorites()),
      ],
    );
    addTearDown(container.dispose);
  });

  test('arama: yazarken tek istek gider, geç gelen eski cevap ekranı ezmez', () async {
    final provider = searchControllerProvider(const SearchFilters());
    container.listen(provider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    expect(repo.searches, hasLength(1));

    final controller = container.read(provider.notifier)
      ..setText('o')
      ..setText('ot')
      ..setText('oto');
    await Future<void>.delayed(BusinessSearchController.debounce + const Duration(milliseconds: 60));
    expect(repo.searches, hasLength(2), reason: 'üç harf için tek istek');
    expect(repo.searches.last.$1.text, 'oto');

    repo.searches.last.$2.complete(BusinessPage(items: [business('yeni')]));
    await Future<void>.delayed(Duration.zero);
    repo.searches.first.$2.complete(BusinessPage(items: [business('eski')]));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(provider).results.requireValue.single.id, 'yeni');
    expect(controller.initial, const SearchFilters());
  });

  test('arama: sonraki sayfa imleçle eklenir', () async {
    final provider = searchControllerProvider(const SearchFilters());
    container.listen(provider, (_, _) {});
    await Future<void>.delayed(Duration.zero);
    repo.searches.first.$2.complete(BusinessPage(items: [business('1')], nextCursor: 'c'));
    await Future<void>.delayed(Duration.zero);
    unawaited(container.read(provider.notifier).loadMore());
    unawaited(container.read(provider.notifier).loadMore());
    expect(repo.searches, hasLength(2), reason: 'çift kaydırma tek istek üretir');
    repo.searches.last.$2.complete(BusinessPage(items: [business('2')]));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(provider).results.requireValue.map((b) => b.id), ['1', '2']);
  });

  test('harita: hareket sorgu üretmez, yalnızca "Bu bölgede ara" düğmesini açar', () async {
    final sub = container.listen(mapControllerProvider, (_, _) {});
    final map = container.read(mapControllerProvider.notifier)..onIdle(FakeMapService.istanbul);
    expect(repo.bounds, hasLength(1), reason: 'ilk görünüm kendiliğinden yüklenir');
    repo.bounds.single.complete([business('a')]);
    await Future<void>.delayed(Duration.zero);

    for (var i = 0; i < 5; i++) {
      map.onIdle(const GeoBounds(40.9, 28.6, 41.2, 29.1));
    }
    await Future<void>.delayed(const Duration(milliseconds: 350));
    expect(repo.bounds, hasLength(1));
    expect(sub.read().canSearchHere, isTrue);

    unawaited(map.search());
    expect(repo.bounds, hasLength(2));
    expect(sub.read().canSearchHere, isFalse);
  });

  test('favori: sunucu reddederse ekrandaki değişiklik geri alınır', () async {
    container.read(demoStoreProvider).signedIn = true;
    container.listen(favoritesProvider, (_, _) {});
    await container.read(favoritesProvider.future);
    final toggle = container.read(favoritesProvider.notifier).toggle(business('b'));
    await expectLater(toggle, throwsA(isA<NetworkFailure>()));
    expect(container.read(favoritesProvider).requireValue.map((b) => b.id), ['a']);
  });
}
