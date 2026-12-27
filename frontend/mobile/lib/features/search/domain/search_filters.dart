import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/geo.dart';
import '../../business/domain/business.dart';
import '../../reference/domain/reference.dart';
import '../../settings/preferences.dart';

part 'search_filters.freezed.dart';

/// Arayüzdeki filtre durumu. Adları da taşır; sunucuya [toQuery] ile kimlikler gider.
@freezed
abstract class SearchFilters with _$SearchFilters {
  const SearchFilters._();
  const factory SearchFilters({
    @Default('') String text,
    Category? category,
    PlaceChoice? hometown,
    PlaceChoice? place,
    double? radiusMeters,
    double? minimumRating,
    @Default(false) bool openNow,
    @Default(false) bool verifiedOnly,
    @Default(false) bool hasCampaign,
    @Default(BusinessSort.recommended) BusinessSort sort,
  }) = _SearchFilters;

  static const radiusOptions = [1000.0, 5000.0, 10000.0, 25000.0, 50000.0];

  BusinessQuery toQuery({GeoPoint? origin, int? preferredHometownCityId}) => BusinessQuery(
    text: text,
    categoryId: category?.id,
    hometownCityId: hometown?.cityId,
    hometownDistrictId: hometown?.districtId,
    cityId: place?.cityId,
    districtId: place?.districtId,
    radiusMeters: radiusMeters,
    minimumRating: minimumRating,
    openNow: openNow,
    verifiedOnly: verifiedOnly,
    hasCampaign: hasCampaign,
    sort: sort,
    origin: origin,
    preferredHometownCityId: preferredHometownCityId,
  );

  int get activeCount => [
    hometown,
    place,
    radiusMeters,
    minimumRating,
    if (openNow) 1,
    if (verifiedOnly) 1,
    if (hasCampaign) 1,
  ].nonNulls.length;
}
