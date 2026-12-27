import 'package:freezed_annotation/freezed_annotation.dart';

part 'reference.freezed.dart';

@freezed
abstract class City with _$City {
  const factory City({required int id, required String name, required double latitude, required double longitude}) =
      _City;
}

@freezed
abstract class District with _$District {
  const factory District({required int id, required int cityId, required String name}) = _District;
}

@freezed
abstract class Category with _$Category {
  const factory Category({
    required String id,
    String? parentId,
    required String name,
    required String slug,
    required String iconKey,
    required String colorKey,
    @Default(true) bool campaignsAllowed,
  }) = _Category;
}

abstract interface class ReferenceRepository {
  Future<List<City>> cities();
  Future<List<District>> districts(int cityId);
  Future<List<Category>> categories();
}
