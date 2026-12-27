// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reference_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

CityDto _$CityDtoFromJson(Map<String, dynamic> json) => CityDto(
  (json['id'] as num).toInt(),
  json['name'] as String,
  (json['latitude'] as num).toDouble(),
  (json['longitude'] as num).toDouble(),
);

Map<String, dynamic> _$CityDtoToJson(CityDto instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'latitude': instance.latitude,
  'longitude': instance.longitude,
};

DistrictDto _$DistrictDtoFromJson(Map<String, dynamic> json) =>
    DistrictDto((json['id'] as num).toInt(), (json['city_id'] as num).toInt(), json['name'] as String);

Map<String, dynamic> _$DistrictDtoToJson(DistrictDto instance) => <String, dynamic>{
  'id': instance.id,
  'city_id': instance.cityId,
  'name': instance.name,
};

CategoryDto _$CategoryDtoFromJson(Map<String, dynamic> json) => CategoryDto(
  json['id'] as String,
  json['parent_id'] as String?,
  json['name'] as String,
  json['slug'] as String,
  json['icon_key'] as String,
  json['color_key'] as String,
  json['campaigns_allowed'] as bool? ?? true,
);

Map<String, dynamic> _$CategoryDtoToJson(CategoryDto instance) => <String, dynamic>{
  'id': instance.id,
  'parent_id': instance.parentId,
  'name': instance.name,
  'slug': instance.slug,
  'icon_key': instance.iconKey,
  'color_key': instance.colorKey,
  'campaigns_allowed': instance.campaignsAllowed,
};
