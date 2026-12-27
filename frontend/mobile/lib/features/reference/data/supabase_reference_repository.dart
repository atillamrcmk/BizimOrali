import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_mapper.dart';
import '../../../core/storage/local_store.dart';
import '../domain/reference.dart';
import 'reference_dto.dart';

/// Sabit verileri önce cihazdan okur, 7 günden eskiyse yeniler. Ağ yoksa eski kopya kullanılır.
class SupabaseReferenceRepository implements ReferenceRepository {
  SupabaseReferenceRepository(this._client, this._store);
  final SupabaseClient _client;
  final LocalStore _store;
  static const _maxAge = Duration(days: 7);

  @override
  Future<List<City>> cities() async => (await _cached(
    'cache.cities',
    () => _client.from('cities').select('id, name, latitude, longitude').order('name', ascending: true),
  )).map((j) => CityDto.fromJson(j).toEntity()).toList();

  @override
  Future<List<District>> districts(int cityId) async => (await _cached(
    'cache.districts.$cityId',
    () => _client.from('districts').select('id, city_id, name').eq('city_id', cityId).order('name', ascending: true),
  )).map((j) => DistrictDto.fromJson(j).toEntity()).toList();

  @override
  Future<List<Category>> categories() async => (await _cached(
    'cache.categories',
    () => _client
        .from('categories')
        .select('id, parent_id, name, slug, icon_key, color_key, campaigns_allowed')
        .order('sort_order', ascending: true),
  )).map((j) => CategoryDto.fromJson(j).toEntity()).toList();

  Future<List<Map<String, dynamic>>> _cached(String key, Future<List<Map<String, dynamic>>> Function() fetch) async {
    final cached = _store.getJson(key);
    List<Map<String, dynamic>>? rows;
    if (cached case {'at': final String at, 'rows': final List<dynamic> list}) {
      rows = list.cast<Map<String, dynamic>>();
      final age = DateTime.now().difference(DateTime.tryParse(at) ?? DateTime(2000));
      if (age < _maxAge) return rows;
    }
    try {
      final fresh = await guard(fetch);
      await _store.setJson(key, {'at': DateTime.now().toIso8601String(), 'rows': fresh});
      return fresh;
    } on Failure {
      if (rows != null) return rows;
      rethrow;
    }
  }
}
