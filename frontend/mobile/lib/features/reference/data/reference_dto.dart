import 'package:json_annotation/json_annotation.dart';

import '../domain/reference.dart';

part 'reference_dto.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class CityDto {
  CityDto(this.id, this.name, this.latitude, this.longitude);
  factory CityDto.fromJson(Map<String, dynamic> json) => _$CityDtoFromJson(json);
  final int id;
  final String name;
  final double latitude;
  final double longitude;
  Map<String, dynamic> toJson() => _$CityDtoToJson(this);
  City toEntity() => City(id: id, name: name, latitude: latitude, longitude: longitude);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class DistrictDto {
  DistrictDto(this.id, this.cityId, this.name);
  factory DistrictDto.fromJson(Map<String, dynamic> json) => _$DistrictDtoFromJson(json);
  final int id;
  final int cityId;
  final String name;
  Map<String, dynamic> toJson() => _$DistrictDtoToJson(this);
  District toEntity() => District(id: id, cityId: cityId, name: name);
}

@JsonSerializable(fieldRename: FieldRename.snake)
class CategoryDto {
  CategoryDto(this.id, this.parentId, this.name, this.slug, this.iconKey, this.colorKey, this.campaignsAllowed);
  factory CategoryDto.fromJson(Map<String, dynamic> json) => _$CategoryDtoFromJson(json);
  final String id;
  final String? parentId;
  final String name;
  final String slug;
  final String iconKey;
  final String colorKey;
  @JsonKey(defaultValue: true)
  final bool campaignsAllowed;
  Map<String, dynamic> toJson() => _$CategoryDtoToJson(this);
  Category toEntity() => Category(
    id: id,
    parentId: parentId,
    name: name,
    slug: slug,
    iconKey: iconKey,
    colorKey: colorKey,
    campaignsAllowed: campaignsAllowed,
  );
}
