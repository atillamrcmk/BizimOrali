import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/storage/local_store.dart';

/// Seçilen yer: kimlik sorgularda, ad ekranda kullanılır.
class PlaceChoice {
  const PlaceChoice({required this.cityId, required this.cityName, this.districtId, this.districtName});
  final int cityId;
  final String cityName;
  final int? districtId;
  final String? districtName;

  String get label => districtName == null ? cityName : '$districtName, $cityName';

  Map<String, Object?> toJson() => {'c': cityId, 'cn': cityName, 'd': districtId, 'dn': districtName};
  static PlaceChoice? fromJson(Object? json) => json is Map && json['c'] is int
      ? PlaceChoice(
          cityId: json['c'] as int,
          cityName: json['cn'] as String,
          districtId: json['d'] as int?,
          districtName: json['dn'] as String?,
        )
      : null;
}

class Preferences {
  const Preferences({
    this.onboardingDone = false,
    this.placesDone = false,
    this.hometown,
    this.residence,
    this.themeMode = ThemeMode.light,
  });
  final bool onboardingDone;
  final bool placesDone;
  final PlaceChoice? hometown;
  final PlaceChoice? residence;
  final ThemeMode themeMode;
}

/// Hesaptan bağımsız cihaz tercihleri. Misafir de kullanabilsin diye yereldedir;
/// oturum açıksa profil ekranı aynı seçimi sunucuya da yazar.
class PreferencesController extends Notifier<Preferences> {
  LocalStore get _store => ref.read(localStoreProvider);

  @override
  Preferences build() => Preferences(
    onboardingDone: _store.getBool('onboarding_done'),
    placesDone: _store.getBool('places_done'),
    hometown: PlaceChoice.fromJson(_store.getJson('hometown')),
    residence: PlaceChoice.fromJson(_store.getJson('residence')),
    themeMode: ThemeMode.values.asNameMap()[_store.getString('theme')] ?? ThemeMode.light,
  );

  Future<void> completeOnboarding() => _write(() => _store.setBool('onboarding_done', true));

  Future<void> savePlaces({PlaceChoice? hometown, PlaceChoice? residence}) => _write(() async {
    await _store.setBool('places_done', true);
    await _setPlace('hometown', hometown);
    await _setPlace('residence', residence);
  });

  Future<void> setHometown(PlaceChoice? place) => _write(() => _setPlace('hometown', place));
  Future<void> setResidence(PlaceChoice? place) => _write(() => _setPlace('residence', place));
  Future<void> setThemeMode(ThemeMode mode) => _write(() => _store.setString('theme', mode.name));

  Future<void> _setPlace(String key, PlaceChoice? place) =>
      place == null ? _store.remove(key) : _store.setJson(key, place.toJson());

  Future<void> _write(Future<void> Function() change) async {
    await change();
    if (ref.mounted) state = build();
  }
}

final preferencesProvider = NotifierProvider<PreferencesController, Preferences>(PreferencesController.new);
