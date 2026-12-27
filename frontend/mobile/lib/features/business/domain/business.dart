import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/utils/geo.dart';

part 'business.freezed.dart';

/// Liste, harita ve favorilerde gösterilen kart bilgisi.
@freezed
abstract class BusinessSummary with _$BusinessSummary {
  const BusinessSummary._();
  const factory BusinessSummary({
    required String id,
    required String name,
    required String categoryId,
    required String categoryName,
    required String categoryIcon,
    required String categoryColor,
    String? hometownCity,
    String? hometownDistrict,
    required String city,
    required String district,
    String? neighborhood,
    required double latitude,
    required double longitude,
    required double averageRating,
    required int reviewCount,
    @Default(false) bool isVerified,
    @Default(false) bool isSynthetic,
    String? coverImagePath,
    String? logoPath,

    /// null: işletme çalışma saati belirtmemiş.
    bool? isOpen,
    String? campaignTitle,
    double? distanceMeters,
  }) = _BusinessSummary;

  GeoPoint get location => GeoPoint(latitude, longitude);
}

@freezed
abstract class WorkingDay with _$WorkingDay {
  const factory WorkingDay({
    /// ISO: 1 = Pazartesi … 7 = Pazar
    required int dayOfWeek,

    /// "HH:mm"; kapanış açılıştan küçükse ertesi güne taşar.
    String? openTime,
    String? closeTime,
    @Default(false) bool isClosed,
    @Default(false) bool isOpen24Hours,
  }) = _WorkingDay;
}

@freezed
abstract class ServiceItem with _$ServiceItem {
  const factory ServiceItem({
    required String id,
    required String name,
    String? description,
    num? priceFrom,
    num? priceTo,
  }) = _ServiceItem;
}

@freezed
abstract class GalleryImage with _$GalleryImage {
  const factory GalleryImage({required String id, required String storagePath, required String thumbnailPath}) =
      _GalleryImage;
}

enum CampaignStatus { draft, active, paused }

@freezed
abstract class Campaign with _$Campaign {
  const Campaign._();
  const factory Campaign({
    required String id,
    required String title,
    String? description,
    num? discountPercentage,
    required DateTime startsAt,
    required DateTime endsAt,
    @Default(CampaignStatus.active) CampaignStatus status,
  }) = _Campaign;

  bool isRunning(DateTime now) => status == CampaignStatus.active && !now.isBefore(startsAt) && now.isBefore(endsAt);
}

@freezed
abstract class RatingSummary with _$RatingSummary {
  const factory RatingSummary({
    @Default(0) double average,
    @Default(0) int count,

    /// Yıldız (1–5) -> adet
    @Default({}) Map<int, int> distribution,
  }) = _RatingSummary;
}

@freezed
abstract class BusinessDetail with _$BusinessDetail {
  const factory BusinessDetail({
    required BusinessSummary summary,
    String? description,
    String? address,
    String? phone,
    String? whatsapp,
    String? website,
    String? instagram,
    @Default([]) List<WorkingDay> workingHours,
    @Default([]) List<ServiceItem> services,
    @Default([]) List<GalleryImage> images,
    @Default([]) List<Campaign> campaigns,
    @Default(RatingSummary()) RatingSummary ratingSummary,
    @Default(false) bool isMember,

    /// Doluysa kayıt çevrimdışı önbellekten gelmiştir.
    DateTime? cachedAt,
  }) = _BusinessDetail;
}

enum BusinessSort {
  recommended('Önerilen'),
  nearest('En yakın'),
  highestRated('En yüksek puan'),
  mostReviewed('En çok değerlendirilen'),
  newest('En yeni');

  const BusinessSort(this.label);
  final String label;
}

@freezed
abstract class BusinessQuery with _$BusinessQuery {
  const BusinessQuery._();
  const factory BusinessQuery({
    @Default('') String text,
    String? categoryId,
    int? hometownCityId,
    int? hometownDistrictId,
    int? cityId,
    int? districtId,
    double? minimumRating,
    double? radiusMeters,
    @Default(false) bool openNow,
    @Default(false) bool verifiedOnly,
    @Default(false) bool hasCampaign,
    @Default(BusinessSort.recommended) BusinessSort sort,
    GeoPoint? origin,
    int? preferredHometownCityId,
  }) = _BusinessQuery;

  int get activeFilterCount => [
    hometownCityId,
    hometownDistrictId,
    cityId,
    districtId,
    minimumRating,
    radiusMeters,
    if (openNow) true,
    if (verifiedOnly) true,
    if (hasCampaign) true,
  ].nonNulls.length;
}

@freezed
abstract class BusinessPage with _$BusinessPage {
  const factory BusinessPage({@Default([]) List<BusinessSummary> items, String? nextCursor}) = _BusinessPage;
}

enum BusinessEvent {
  profileView('profile_view'),
  phoneTap('phone_tap'),
  whatsappTap('whatsapp_tap'),
  directionsTap('directions_tap');

  const BusinessEvent(this.code);
  final String code;
}

abstract interface class BusinessRepository {
  Future<BusinessPage> search(BusinessQuery query, {String? cursor, int limit = 20});
  Future<List<BusinessSummary>> inBounds(
    GeoBounds bounds, {
    String? categoryId,
    int? hometownCityId,
    GeoPoint? origin,
    double? radiusMeters,
  });

  /// Yayında değilse [NotFoundFailure]; ağ yoksa varsa son önbellek (`cachedAt` dolu) döner.
  Future<BusinessDetail> details(String id, {GeoPoint? origin});
  List<BusinessSummary> recentlyViewed();
  Future<void> track(String id, BusinessEvent event);
}
