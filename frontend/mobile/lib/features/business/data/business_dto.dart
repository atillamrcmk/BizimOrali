import 'package:json_annotation/json_annotation.dart';

import '../domain/business.dart';

part 'business_dto.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class BusinessCardDto {
  BusinessCardDto({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.categoryIcon,
    required this.categoryColor,
    this.hometownCityName,
    this.hometownDistrictName,
    required this.cityName,
    required this.districtName,
    this.neighborhood,
    required this.latitude,
    required this.longitude,
    required this.averageRating,
    required this.reviewCount,
    required this.isVerified,
    required this.isSynthetic,
    this.coverImagePath,
    this.logoPath,
    this.isOpen,
    this.campaignTitle,
    this.distanceMeters,
    this.cursor,
  });
  factory BusinessCardDto.fromJson(Map<String, dynamic> json) => _$BusinessCardDtoFromJson(json);
  factory BusinessCardDto.fromEntity(BusinessSummary b) => BusinessCardDto(
    id: b.id,
    name: b.name,
    categoryId: b.categoryId,
    categoryName: b.categoryName,
    categoryIcon: b.categoryIcon,
    categoryColor: b.categoryColor,
    hometownCityName: b.hometownCity,
    hometownDistrictName: b.hometownDistrict,
    cityName: b.city,
    districtName: b.district,
    neighborhood: b.neighborhood,
    latitude: b.latitude,
    longitude: b.longitude,
    averageRating: b.averageRating,
    reviewCount: b.reviewCount,
    isVerified: b.isVerified,
    isSynthetic: b.isSynthetic,
    coverImagePath: b.coverImagePath,
    logoPath: b.logoPath,
  );

  final String id;
  final String name;
  final String categoryId;
  final String categoryName;
  final String categoryIcon;
  final String categoryColor;
  final String? hometownCityName;
  final String? hometownDistrictName;
  final String cityName;
  final String districtName;
  final String? neighborhood;
  final double latitude;
  final double longitude;
  final double averageRating;
  final int reviewCount;
  final bool isVerified;
  final bool isSynthetic;
  final String? coverImagePath;
  final String? logoPath;
  final bool? isOpen;
  final String? campaignTitle;
  final double? distanceMeters;
  final String? cursor;

  Map<String, dynamic> toJson() => _$BusinessCardDtoToJson(this);

  BusinessSummary toEntity() => BusinessSummary(
    id: id,
    name: name,
    categoryId: categoryId,
    categoryName: categoryName,
    categoryIcon: categoryIcon,
    categoryColor: categoryColor,
    hometownCity: hometownCityName,
    hometownDistrict: hometownDistrictName,
    city: cityName,
    district: districtName,
    neighborhood: neighborhood,
    latitude: latitude,
    longitude: longitude,
    averageRating: averageRating,
    reviewCount: reviewCount,
    isVerified: isVerified,
    isSynthetic: isSynthetic,
    coverImagePath: coverImagePath,
    logoPath: logoPath,
    isOpen: isOpen,
    campaignTitle: campaignTitle,
    distanceMeters: distanceMeters,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake)
class WorkingDayDto {
  WorkingDayDto(this.dayOfWeek, this.openTime, this.closeTime, this.isClosed, this.isOpen24Hours);
  factory WorkingDayDto.fromJson(Map<String, dynamic> json) => _$WorkingDayDtoFromJson(json);

  /// Form, geri alınabilsin diye kapalı günün saatini saklar; veritabanı ise kabul etmez.
  factory WorkingDayDto.fromEntity(WorkingDay d) {
    final hasHours = !d.isClosed && !d.isOpen24Hours;
    return WorkingDayDto(
      d.dayOfWeek,
      hasHours ? d.openTime : null,
      hasHours ? d.closeTime : null,
      d.isClosed,
      d.isOpen24Hours,
    );
  }
  final int dayOfWeek;
  final String? openTime;
  final String? closeTime;
  final bool isClosed;
  @JsonKey(name: 'is_open_24_hours')
  final bool isOpen24Hours;
  Map<String, dynamic> toJson() => _$WorkingDayDtoToJson(this);
  WorkingDay toEntity() => WorkingDay(
    dayOfWeek: dayOfWeek,
    openTime: openTime,
    closeTime: closeTime,
    isClosed: isClosed,
    isOpen24Hours: isOpen24Hours,
  );
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class ServiceDto {
  ServiceDto(this.id, this.name, this.description, this.priceFrom, this.priceTo);
  factory ServiceDto.fromJson(Map<String, dynamic> json) => _$ServiceDtoFromJson(json);
  final String id;
  final String name;
  final String? description;
  final num? priceFrom;
  final num? priceTo;
  ServiceItem toEntity() =>
      ServiceItem(id: id, name: name, description: description, priceFrom: priceFrom, priceTo: priceTo);
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
class CampaignDto {
  CampaignDto(this.id, this.title, this.description, this.discountPercentage, this.startsAt, this.endsAt, this.status);
  factory CampaignDto.fromJson(Map<String, dynamic> json) => _$CampaignDtoFromJson(json);
  final String id;
  final String title;
  final String? description;
  final num? discountPercentage;
  final DateTime startsAt;
  final DateTime endsAt;
  @JsonKey(unknownEnumValue: CampaignStatus.paused)
  final CampaignStatus status;
  Campaign toEntity() => Campaign(
    id: id,
    title: title,
    description: description,
    discountPercentage: discountPercentage,
    startsAt: startsAt,
    endsAt: endsAt,
    status: status,
  );
}

/// `get_business_details` cevabı: kart alanları ile ayrıntılar aynı nesnededir.
BusinessDetail businessDetailFromJson(Map<String, dynamic> json, {DateTime? cachedAt}) {
  List<T> list<T>(String key, T Function(Map<String, dynamic>) convert) =>
      ((json[key] as List?) ?? const []).map((e) => convert((e as Map).cast<String, dynamic>())).toList();
  final rating = (json['rating_summary'] as Map).cast<String, dynamic>();
  final summary = BusinessCardDto.fromJson(json).toEntity();
  final campaigns = list('campaigns', (j) => CampaignDto.fromJson(j).toEntity());
  return BusinessDetail(
    // Önbellekten okunuyorsa açık/kapalı bilgisi geçersizdir.
    summary: cachedAt == null ? summary : summary.copyWith(isOpen: null, distanceMeters: null),
    description: json['description'] as String?,
    address: json['address'] as String?,
    phone: json['phone'] as String?,
    whatsapp: json['whatsapp'] as String?,
    website: json['website'] as String?,
    instagram: json['instagram'] as String?,
    workingHours: list('working_hours', (j) => WorkingDayDto.fromJson(j).toEntity()),
    services: list('services', (j) => ServiceDto.fromJson(j).toEntity()),
    images: list(
      'images',
      (j) => GalleryImage(
        id: j['id'] as String,
        storagePath: j['storage_path'] as String,
        thumbnailPath: j['thumbnail_path'] as String,
      ),
    ),
    campaigns: campaigns.where((c) => c.isRunning(DateTime.now())).toList(),
    ratingSummary: ratingSummaryFromJson(rating),
    isMember: json['is_member'] as bool? ?? false,
    cachedAt: cachedAt,
  );
}

RatingSummary ratingSummaryFromJson(Map<String, dynamic> json) => RatingSummary(
  average: (json['average'] as num).toDouble(),
  count: json['count'] as int,
  distribution: {
    for (final e in (json['distribution'] as Map).entries) int.parse(e.key as String): (e.value as num).toInt(),
  },
);
