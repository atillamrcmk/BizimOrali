import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/services/image_service.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../reference/reference_providers.dart';
import '../../settings/preferences.dart';
import '../domain/profile.dart';

/// Misafirde null.
class ProfileController extends AsyncNotifier<Profile?> {
  @override
  Future<Profile?> build() async {
    if (ref.watch(currentUserProvider) == null) return null;
    final profile = await ref.watch(profileRepositoryProvider).get();
    await _adoptPlaces(profile);
    return profile;
  }

  /// Yeni cihazda giriş yapınca, cihazda seçim yoksa hesaptaki memleket ve şehir kullanılır.
  Future<void> _adoptPlaces(Profile profile) async {
    final prefs = ref.read(preferencesProvider);
    if (prefs.hometown != null || prefs.residence != null) return;
    if (profile.hometownCityId == null && profile.residenceCityId == null) return;
    try {
      final hometown = await _choice(profile.hometownCityId, profile.hometownDistrictId);
      final residence = await _choice(profile.residenceCityId, profile.residenceDistrictId);
      if (ref.mounted) {
        await ref.read(preferencesProvider.notifier).savePlaces(hometown: hometown, residence: residence);
      }
    } catch (_) {
      // Yalnızca kolaylık: başarısız olursa kullanıcı yeri elle seçebilir.
    }
  }

  Future<PlaceChoice?> _choice(int? cityId, int? districtId) async {
    if (cityId == null) return null;
    final city = (await ref.read(citiesProvider.future)).firstWhere((c) => c.id == cityId);
    final district = districtId == null
        ? null
        : (await ref.read(districtsProvider(cityId).future)).where((d) => d.id == districtId).firstOrNull;
    return PlaceChoice(cityId: city.id, cityName: city.name, districtId: district?.id, districtName: district?.name);
  }

  Future<void> save(Profile profile) async {
    final saved = await ref.read(profileRepositoryProvider).update(profile);
    if (ref.mounted) state = AsyncData(saved);
  }

  Future<void> changeAvatar(ProcessedImage image) async {
    final saved = await ref.read(profileRepositoryProvider).changeAvatar(state.requireValue!, image);
    if (ref.mounted) state = AsyncData(saved);
  }

  /// Cihazdaki yer tercihlerini hesaba da yazar (oturum açıksa).
  Future<void> syncPlaces() async {
    final profile = state.value;
    if (profile == null) return;
    final prefs = ref.read(preferencesProvider);
    await save(
      profile.copyWith(
        hometownCityId: prefs.hometown?.cityId,
        hometownDistrictId: prefs.hometown?.districtId,
        residenceCityId: prefs.residence?.cityId,
        residenceDistrictId: prefs.residence?.districtId,
      ),
    );
  }
}

final profileProvider = AsyncNotifierProvider<ProfileController, Profile?>(ProfileController.new);
