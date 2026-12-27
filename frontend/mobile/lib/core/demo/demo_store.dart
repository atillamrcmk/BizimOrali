import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../../features/business/domain/business.dart';
import '../../features/business/domain/opening_hours.dart';
import '../../features/business_management/domain/managed_business.dart';
import '../../features/profile/domain/profile.dart';
import '../../features/reference/domain/reference.dart';
import '../../features/reviews/domain/review.dart';
import '../errors/failure.dart';

/// Demo modunun bellekteki veritabanı. Uygulama kapanınca sıfırlanır.
class DemoStore {
  Future<void>? _loading;
  late final List<City> cities;
  late final List<District> districts;
  late final List<Category> categories;
  final Map<String, BusinessDetail> businesses = {};
  final Map<String, List<Review>> reviews = {};
  final Map<String, DateTime> createdAt = {};
  final Map<String, ({int? hometownCityId, int? hometownDistrictId, int cityId, int districtId})> places = {};
  final List<String> favorites = [];
  final Map<String, ManagedBusiness> managed = {};
  Profile profile = const Profile(id: 'demo', displayName: 'Demo Kullanıcı');
  bool signedIn = false;
  int _nextId = 0;

  String newId() => 'demo-${_nextId++}';

  void requireUser() {
    if (!signedIn) throw const AuthenticationFailure('Bu işlem için giriş yap.');
  }

  Future<void> ready() async {
    if (businesses.isEmpty) await (_loading ??= _load());
  }

  Future<void> _load() async {
    final ref = jsonDecode(await rootBundle.loadString('assets/demo/reference.json')) as Map<String, dynamic>;
    List<Map<String, dynamic>> rows(String key) => (ref[key] as List).cast<Map<String, dynamic>>();
    cities = [
      for (final c in rows('cities'))
        City(
          id: c['id'] as int,
          name: c['name'] as String,
          latitude: (c['latitude'] as num).toDouble(),
          longitude: (c['longitude'] as num).toDouble(),
        ),
    ]..sort((a, b) => a.id.compareTo(b.id));
    districts = [
      for (final d in rows('districts'))
        District(id: d['id'] as int, cityId: d['city_id'] as int, name: d['name'] as String),
    ];
    categories = [
      for (final c in rows('categories'))
        Category(
          id: c['id'] as String,
          parentId: c['parent_id'] as String?,
          name: c['name'] as String,
          slug: c['slug'] as String,
          iconKey: c['icon_key'] as String,
          colorKey: c['color_key'] as String,
        ),
    ];
    final data = (jsonDecode(await rootBundle.loadString('assets/demo/businesses.json')) as List)
        .cast<Map<String, dynamic>>();
    for (final b in data) {
      _addBusiness(b);
    }
  }

  City city(int id) => cities.firstWhere((c) => c.id == id);
  District district(int id) => districts.firstWhere((d) => d.id == id);
  Category category(String id) => categories.firstWhere((c) => c.id == id);

  void _addBusiness(Map<String, dynamic> j) {
    final now = DateTime.now();
    final id = j['id'] as String;
    final cat = category(j['category_id'] as String);
    final hours = [
      for (final h in (j['working_hours'] as List).cast<Map<String, dynamic>>())
        WorkingDay(
          dayOfWeek: h['day_of_week'] as int,
          openTime: h['open_time'] as String?,
          closeTime: h['close_time'] as String?,
          isClosed: h['is_closed'] as bool,
          isOpen24Hours: h['is_open_24_hours'] as bool,
        ),
    ];
    final campaigns = [
      for (final c in (j['campaigns'] as List).cast<Map<String, dynamic>>())
        Campaign(
          id: c['id'] as String,
          title: c['title'] as String,
          discountPercentage: c['discount'] as num,
          startsAt: now.add(Duration(days: c['from'] as int)),
          endsAt: now.add(Duration(days: c['to'] as int)),
        ),
    ].where((c) => c.isRunning(now)).toList();
    reviews[id] = [
      for (final r in (j['reviews'] as List).cast<Map<String, dynamic>>())
        Review(
          id: r['id'] as String,
          rating: r['rating'] as int,
          comment: r['comment'] as String?,
          createdAt: now.subtract(Duration(days: r['days_ago'] as int)),
          authorName: r['author'] as String,
          authorHometown: r['hometown'] as String?,
          reply: r['reply'] == null
              ? null
              : ReviewReply(id: 'reply-${r['id']}', content: r['reply'] as String, createdAt: now),
        ),
    ];
    createdAt[id] = now.subtract(Duration(days: j['created_days_ago'] as int));
    places[id] = (
      hometownCityId: j['hometown_city_id'] as int,
      hometownDistrictId: j['hometown_district_id'] as int,
      cityId: j['city_id'] as int,
      districtId: j['district_id'] as int,
    );
    businesses[id] = BusinessDetail(
      summary: BusinessSummary(
        id: id,
        name: j['name'] as String,
        categoryId: cat.id,
        categoryName: cat.name,
        categoryIcon: cat.iconKey,
        categoryColor: cat.colorKey,
        hometownCity: city(j['hometown_city_id'] as int).name,
        hometownDistrict: district(j['hometown_district_id'] as int).name,
        city: city(j['city_id'] as int).name,
        district: district(j['district_id'] as int).name,
        neighborhood: j['neighborhood'] as String?,
        latitude: (j['latitude'] as num).toDouble(),
        longitude: (j['longitude'] as num).toDouble(),
        averageRating: 0,
        reviewCount: 0,
        isVerified: j['is_verified'] as bool,
        isSynthetic: true,
        campaignTitle: campaigns.firstOrNull?.title,
      ),
      description: j['description'] as String?,
      address: j['address'] as String?,
      phone: j['phone'] as String?,
      whatsapp: j['phone'] as String?,
      workingHours: hours,
      services: [
        for (final s in (j['services'] as List).cast<Map<String, dynamic>>())
          ServiceItem(
            id: s['id'] as String,
            name: s['name'] as String,
            priceFrom: s['price_from'] as num?,
            priceTo: s['price_to'] as num?,
          ),
      ],
      campaigns: campaigns,
    );
    refreshRating(id);
  }

  void refreshRating(String id) {
    final list = reviews[id]!;
    final average = list.isEmpty ? 0.0 : list.fold(0, (sum, r) => sum + r.rating) / list.length;
    final detail = businesses[id]!;
    businesses[id] = detail.copyWith(
      summary: detail.summary.copyWith(averageRating: average, reviewCount: list.length),
      ratingSummary: RatingSummary(
        average: average,
        count: list.length,
        distribution: {for (var s = 1; s <= 5; s++) s: list.where((r) => r.rating == s).length},
      ),
    );
  }

  BusinessSummary live(BusinessDetail d) => d.summary.copyWith(isOpen: isOpenAt(d.workingHours, istanbulNow()));
}
