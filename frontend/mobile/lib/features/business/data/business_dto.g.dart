// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'business_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BusinessCardDto _$BusinessCardDtoFromJson(Map<String, dynamic> json) => BusinessCardDto(
  id: json['id'] as String,
  name: json['name'] as String,
  categoryId: json['category_id'] as String,
  categoryName: json['category_name'] as String,
  categoryIcon: json['category_icon'] as String,
  categoryColor: json['category_color'] as String,
  hometownCityName: json['hometown_city_name'] as String?,
  hometownDistrictName: json['hometown_district_name'] as String?,
  cityName: json['city_name'] as String,
  districtName: json['district_name'] as String,
  neighborhood: json['neighborhood'] as String?,
  latitude: (json['latitude'] as num).toDouble(),
  longitude: (json['longitude'] as num).toDouble(),
  averageRating: (json['average_rating'] as num).toDouble(),
  reviewCount: (json['review_count'] as num).toInt(),
  isVerified: json['is_verified'] as bool,
  isSynthetic: json['is_synthetic'] as bool,
  coverImagePath: json['cover_image_path'] as String?,
  logoPath: json['logo_path'] as String?,
  isOpen: json['is_open'] as bool?,
  campaignTitle: json['campaign_title'] as String?,
  distanceMeters: (json['distance_meters'] as num?)?.toDouble(),
  cursor: json['cursor'] as String?,
);

Map<String, dynamic> _$BusinessCardDtoToJson(BusinessCardDto instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'category_id': instance.categoryId,
  'category_name': instance.categoryName,
  'category_icon': instance.categoryIcon,
  'category_color': instance.categoryColor,
  'hometown_city_name': instance.hometownCityName,
  'hometown_district_name': instance.hometownDistrictName,
  'city_name': instance.cityName,
  'district_name': instance.districtName,
  'neighborhood': instance.neighborhood,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
  'average_rating': instance.averageRating,
  'review_count': instance.reviewCount,
  'is_verified': instance.isVerified,
  'is_synthetic': instance.isSynthetic,
  'cover_image_path': instance.coverImagePath,
  'logo_path': instance.logoPath,
  'is_open': instance.isOpen,
  'campaign_title': instance.campaignTitle,
  'distance_meters': instance.distanceMeters,
  'cursor': instance.cursor,
};

WorkingDayDto _$WorkingDayDtoFromJson(Map<String, dynamic> json) => WorkingDayDto(
  (json['day_of_week'] as num).toInt(),
  json['open_time'] as String?,
  json['close_time'] as String?,
  json['is_closed'] as bool,
  json['is_open_24_hours'] as bool,
);

Map<String, dynamic> _$WorkingDayDtoToJson(WorkingDayDto instance) => <String, dynamic>{
  'day_of_week': instance.dayOfWeek,
  'open_time': instance.openTime,
  'close_time': instance.closeTime,
  'is_closed': instance.isClosed,
  'is_open_24_hours': instance.isOpen24Hours,
};

ServiceDto _$ServiceDtoFromJson(Map<String, dynamic> json) => ServiceDto(
  json['id'] as String,
  json['name'] as String,
  json['description'] as String?,
  json['price_from'] as num?,
  json['price_to'] as num?,
);

CampaignDto _$CampaignDtoFromJson(Map<String, dynamic> json) => CampaignDto(
  json['id'] as String,
  json['title'] as String,
  json['description'] as String?,
  json['discount_percentage'] as num?,
  DateTime.parse(json['starts_at'] as String),
  DateTime.parse(json['ends_at'] as String),
  $enumDecode(_$CampaignStatusEnumMap, json['status'], unknownValue: CampaignStatus.paused),
);

const _$CampaignStatusEnumMap = {
  CampaignStatus.draft: 'draft',
  CampaignStatus.active: 'active',
  CampaignStatus.paused: 'paused',
};
