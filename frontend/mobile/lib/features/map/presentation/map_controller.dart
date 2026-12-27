import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/geo.dart';
import '../../business/domain/business.dart';
import '../../reference/domain/reference.dart';
import '../../settings/preferences.dart';

class MapState {
  const MapState({
    this.businesses = const [],
    this.category,
    this.onlyHometown = false,
    this.radiusMeters,
    this.selected,
    this.isLoading = false,
    this.error,
    this.canSearchHere = false,
  });
  final List<BusinessSummary> businesses;
  final Category? category;
  final bool onlyHometown;
  final double? radiusMeters;
  final BusinessSummary? selected;
  final bool isLoading;
  final Object? error;

  /// Harita son aramadan sonra kaydırıldı: "Bu bölgede ara" görünür.
  final bool canSearchHere;
}

/// Yalnızca görünür dikdörtgen sorgulanır. Harita hareketi sorgu üretmez; 300 ms durunca
/// düğme çıkar. Filtre değişince veya düğmeye basınca sorgulanır, eski cevaplar atılır.
class MapController extends Notifier<MapState> {
  GeoBounds? _visible;
  Timer? _debounce;
  int _request = 0;
  bool _searchedOnce = false;

  @override
  MapState build() {
    ref.onDispose(() => _debounce?.cancel());
    return const MapState();
  }

  void onIdle(GeoBounds bounds) {
    _visible = bounds;
    if (!_searchedOnce) {
      _searchedOnce = true;
      unawaited(search());
      return;
    }
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (ref.mounted && !state.isLoading) _emit(canSearchHere: true);
    });
  }

  void select(BusinessSummary? business) => _emit(selected: () => business);

  void setCategory(Category? category) {
    _emit(category: () => category, selected: () => null);
    unawaited(search());
  }

  void toggleHometown() {
    _emit(onlyHometown: !state.onlyHometown, selected: () => null);
    unawaited(search());
  }

  void setRadius(double? meters) {
    _emit(radiusMeters: () => meters, selected: () => null);
    unawaited(search());
  }

  Future<void> search() async {
    final bounds = _visible;
    if (bounds == null) return;
    _debounce?.cancel();
    final request = ++_request;
    _emit(isLoading: true, canSearchHere: false, error: () => null);
    try {
      final items = await ref
          .read(businessRepositoryProvider)
          .inBounds(
            bounds,
            categoryId: state.category?.id,
            hometownCityId: state.onlyHometown ? ref.read(preferencesProvider).hometown?.cityId : null,
            origin: ref.read(currentLocationProvider),
            radiusMeters: state.radiusMeters,
          );
      if (!ref.mounted || request != _request) return;
      final keep = items.any((b) => b.id == state.selected?.id);
      _emit(businesses: items, isLoading: false, selected: keep ? null : () => null);
    } catch (e) {
      if (ref.mounted && request == _request) _emit(isLoading: false, error: () => e, canSearchHere: true);
    }
  }

  void _emit({
    List<BusinessSummary>? businesses,
    Category? Function()? category,
    bool? onlyHometown,
    double? Function()? radiusMeters,
    BusinessSummary? Function()? selected,
    bool? isLoading,
    Object? Function()? error,
    bool? canSearchHere,
  }) => state = MapState(
    businesses: businesses ?? state.businesses,
    category: category == null ? state.category : category(),
    onlyHometown: onlyHometown ?? state.onlyHometown,
    radiusMeters: radiusMeters == null ? state.radiusMeters : radiusMeters(),
    selected: selected == null ? state.selected : selected(),
    isLoading: isLoading ?? state.isLoading,
    error: error == null ? state.error : error(),
    canSearchHere: canSearchHere ?? state.canSearchHere,
  );
}

final mapControllerProvider = NotifierProvider<MapController, MapState>(MapController.new);
