import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_mapper.dart';
import '../../../core/storage/local_store.dart';
import '../../../core/utils/geo.dart';
import '../domain/business.dart';
import 'business_dto.dart';
import 'recent_businesses.dart';

const _sortCodes = {
  BusinessSort.recommended: 'recommended',
  BusinessSort.nearest: 'nearest',
  BusinessSort.highestRated: 'highest_rated',
  BusinessSort.mostReviewed: 'most_reviewed',
  BusinessSort.newest: 'newest',
};

class SupabaseBusinessRepository implements BusinessRepository {
  SupabaseBusinessRepository(this._client, this._store) : _recent = RecentBusinesses(_store);
  final SupabaseClient _client;
  final LocalStore _store;
  final RecentBusinesses _recent;

  @override
  Future<BusinessPage> search(BusinessQuery q, {String? cursor, int limit = 20}) => guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'search_businesses',
      params: {
        'p_latitude': q.origin?.latitude,
        'p_longitude': q.origin?.longitude,
        'p_radius_meters': q.origin == null ? null : q.radiusMeters,
        'p_hometown_city_id': q.hometownCityId,
        'p_hometown_district_id': q.hometownDistrictId,
        'p_city_id': q.cityId,
        'p_district_id': q.districtId,
        'p_category_id': q.categoryId,
        'p_search_text': q.text.trim().isEmpty ? null : q.text.trim(),
        'p_minimum_rating': q.minimumRating,
        'p_verified_only': q.verifiedOnly,
        'p_open_now': q.openNow,
        'p_has_campaign': q.hasCampaign,
        'p_preferred_hometown_city_id': q.preferredHometownCityId,
        'p_sort_by': _sortCodes[q.sort],
        'p_limit': limit,
        'p_cursor': cursor,
      },
    );
    final cards = _cards(rows);
    return BusinessPage(
      items: cards.map((c) => c.toEntity()).toList(),
      nextCursor: cards.length < limit ? null : cards.last.cursor,
    );
  });

  @override
  Future<List<BusinessSummary>> inBounds(
    GeoBounds b, {
    String? categoryId,
    int? hometownCityId,
    GeoPoint? origin,
    double? radiusMeters,
  }) => guard(() async {
    final rows = await _client.rpc<List<dynamic>>(
      'get_businesses_in_bounds',
      params: {
        'p_min_latitude': b.south,
        'p_min_longitude': b.west,
        'p_max_latitude': b.north,
        'p_max_longitude': b.east,
        'p_category_id': categoryId,
        'p_hometown_city_id': hometownCityId,
        'p_latitude': origin?.latitude,
        'p_longitude': origin?.longitude,
        'p_radius_meters': radiusMeters,
      },
    );
    return _cards(rows).map((c) => c.toEntity()).toList();
  });

  @override
  Future<BusinessDetail> details(String id, {GeoPoint? origin}) async {
    final cacheKey = 'cache.business.$id';
    try {
      final json = await guard(
        () => _client.rpc<Map<String, dynamic>?>(
          'get_business_details',
          params: {'p_business_id': id, 'p_latitude': origin?.latitude, 'p_longitude': origin?.longitude},
        ),
      );
      if (json == null) {
        await _store.remove(cacheKey);
        throw const NotFoundFailure();
      }
      final detail = businessDetailFromJson(json);
      final evicted = _recent.read().skip(9).map((b) => b.id).where((old) => old != id);
      await _recent.add(detail.summary);
      for (final old in evicted) {
        await _store.remove('cache.business.$old');
      }
      await _store.setJson(cacheKey, {'at': DateTime.now().toIso8601String(), 'json': json});
      return detail;
    } on NetworkFailure {
      if (_store.getJson(cacheKey) case {'at': final String at, 'json': final Map<String, dynamic> json}) {
        return businessDetailFromJson(json, cachedAt: DateTime.parse(at));
      }
      rethrow;
    }
  }

  @override
  List<BusinessSummary> recentlyViewed() => _recent.read();

  @override
  Future<void> track(String id, BusinessEvent event) async {
    try {
      await _client.rpc<void>('track_business_event', params: {'p_business_id': id, 'p_event': event.code});
    } catch (_) {
      // İstatistik kaybı kullanıcı akışını bozmaz.
    }
  }
}

List<BusinessCardDto> _cards(List<dynamic> rows) =>
    rows.map((r) => BusinessCardDto.fromJson((r as Map).cast<String, dynamic>())).toList();

/// Favoriler de aynı kart biçimini kullanır.
List<BusinessSummary> businessCardsFromRows(List<dynamic> rows) => _cards(rows).map((c) => c.toEntity()).toList();
