import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/services/location_service.dart';
import '../../business/domain/business.dart';
import '../../search/domain/search_filters.dart';
import '../../settings/preferences.dart';

enum HomeSection { hometown, featured, campaigns, topRated, newest }

/// Bölümün "Tümü" bağlantısı ile şeridin sorgusu aynı filtreden türer; sonuçlar tutarlı kalır.
SearchFilters homeFilters(HomeSection section, Preferences prefs, {required bool hasLocation}) {
  // İlçe değil il genelinde ara: aynı şehirdeki hemşehriler ilçe sınırında kaybolmasın.
  final residence = prefs.residence;
  final base = SearchFilters(
    place: residence == null ? null : PlaceChoice(cityId: residence.cityId, cityName: residence.cityName),
  );
  return switch (section) {
    HomeSection.hometown => base.copyWith(
      hometown: prefs.hometown == null
          ? null
          : PlaceChoice(cityId: prefs.hometown!.cityId, cityName: prefs.hometown!.cityName),
      sort: hasLocation ? BusinessSort.nearest : BusinessSort.recommended,
    ),
    HomeSection.featured => base,
    HomeSection.campaigns => base.copyWith(hasCampaign: true),
    HomeSection.topRated => base.copyWith(sort: BusinessSort.highestRated),
    HomeSection.newest => base.copyWith(sort: BusinessSort.newest),
  };
}

final homeSectionProvider = FutureProvider.family<List<BusinessSummary>, HomeSection>((ref, section) async {
  final prefs = ref.watch(preferencesProvider);
  if (section == HomeSection.hometown && prefs.hometown == null) return const [];
  final origin = ref.watch(currentLocationProvider);
  final filters = homeFilters(section, prefs, hasLocation: origin != null);
  final query = filters.toQuery(origin: origin, preferredHometownCityId: prefs.hometown?.cityId);
  return (await ref.watch(businessRepositoryProvider).search(query, limit: 10)).items;
});
