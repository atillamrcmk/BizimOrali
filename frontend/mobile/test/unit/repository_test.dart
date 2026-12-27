import 'dart:convert';
import 'dart:io';

import 'package:bizim_orali/core/errors/failure.dart';
import 'package:bizim_orali/core/storage/local_store.dart';
import 'package:bizim_orali/core/utils/geo.dart';
import 'package:bizim_orali/features/business/data/supabase_business_repository.dart';
import 'package:bizim_orali/features/business/domain/business.dart';
import 'package:bizim_orali/features/business_management/data/supabase_business_management_repository.dart';
import 'package:bizim_orali/features/business_management/domain/managed_business.dart';
import 'package:bizim_orali/features/reference/data/supabase_reference_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Map<String, dynamic> card(String id) => {
  'id': id,
  'name': 'İşletme $id',
  'category_id': 'c1',
  'category_name': 'Oto Servis',
  'category_icon': 'car',
  'category_color': 'blue',
  'hometown_city_name': 'Bayburt',
  'hometown_district_name': null,
  'city_name': 'İstanbul',
  'district_name': 'Bağcılar',
  'neighborhood': null,
  'latitude': 41.0,
  'longitude': 28.8,
  'average_rating': 4.5,
  'review_count': 4,
  'is_verified': true,
  'is_synthetic': false,
  'cover_image_path': null,
  'logo_path': null,
  'is_open': true,
  'campaign_title': null,
  'distance_meters': 384.2,
  'cursor': 'imlec-$id',
};

void main() {
  late LocalStore store;
  late List<http.Request> requests;
  late Future<http.Response> Function(http.Request) respond;
  late SupabaseClient client;

  http.Response json(Object? body, [int status = 200]) =>
      http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    store = LocalStore(await SharedPreferences.getInstance());
    requests = [];
    client = SupabaseClient(
      'http://test.local',
      'sb_publishable_test',
      httpClient: MockClient((r) async {
        requests.add(r);
        final response = await respond(r);
        return http.Response.bytes(response.bodyBytes, response.statusCode, headers: response.headers, request: r);
      }),
    );
  });
  tearDown(() => client.dispose());

  test('arama parametreleri ve imleç doğru taşınır', () async {
    respond = (_) async => json([card('1'), card('2')]);
    final repo = SupabaseBusinessRepository(client, store);
    final page = await repo.search(
      const BusinessQuery(text: '  oto ', hometownCityId: 69, sort: BusinessSort.nearest, origin: GeoPoint(41, 29)),
      limit: 2,
    );
    final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
    expect(requests.single.url.path, '/rest/v1/rpc/search_businesses');
    expect(body['p_search_text'], 'oto');
    expect(body['p_hometown_city_id'], 69);
    expect(body['p_sort_by'], 'nearest');
    expect(page.items.first.distanceMeters, 384.2);
    expect(page.nextCursor, 'imlec-2');
  });

  test('sayfa dolmadıysa sonraki imleç yoktur', () async {
    respond = (_) async => json([card('1')]);
    expect((await SupabaseBusinessRepository(client, store).search(const BusinessQuery())).nextCursor, isNull);
  });

  test('ağ yoksa bağlı mod sahte veriye düşmez', () async {
    respond = (_) => throw const SocketException('kapalı');
    await expectLater(
      SupabaseBusinessRepository(client, store).search(const BusinessQuery()),
      throwsA(isA<NetworkFailure>()),
    );
  });

  test('yayında olmayan işletme NotFoundFailure olur', () async {
    respond = (_) async => json(null);
    await expectLater(SupabaseBusinessRepository(client, store).details('x'), throwsA(isA<NotFoundFailure>()));
  });

  test('sabit veriler artan sırayla istenir ve önbellekten okunur', () async {
    respond = (_) async => json([
      {'id': 69, 'name': 'Bayburt', 'latitude': 40.2, 'longitude': 40.2},
    ]);
    final repo = SupabaseReferenceRepository(client, store);
    await repo.cities();
    await repo.cities();
    expect(requests, hasLength(1));
    expect(requests.single.url.queryParameters['order'], startsWith('name.asc'));
  });

  test('eski sürümle kaydetme çakışma hatası verir', () async {
    respond = (_) async => json([]);
    final repo = SupabaseBusinessManagementRepository(client);
    await expectLater(
      repo.saveDetails(const ManagedBusiness(id: 'b1', version: 3, name: 'Ad', categoryId: 'c1')),
      throwsA(isA<ConflictFailure>()),
    );
    expect(requests.single.url.queryParameters['version'], 'eq.3');
  });

  test('istemci durum, sahiplik veya doğrulama alanı göndermez', () async {
    respond = (_) async => json([]);
    final repo = SupabaseBusinessManagementRepository(client);
    await expectLater(repo.saveDetails(const ManagedBusiness(id: 'b1', name: 'Ad')), throwsA(isA<ConflictFailure>()));
    final body = jsonDecode(requests.single.body) as Map<String, dynamic>;
    for (final key in ['status', 'owner_id', 'verification_status', 'average_rating', 'is_synthetic']) {
      expect(body.containsKey(key), isFalse, reason: key);
    }
  });
}
