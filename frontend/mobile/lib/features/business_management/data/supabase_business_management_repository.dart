import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_mapper.dart';
import '../../../core/network/image_uploader.dart';
import '../../../core/services/image_service.dart';
import '../../../core/utils/geo.dart';
import '../../business/data/business_dto.dart';
import '../../business/domain/business.dart';
import '../domain/managed_business.dart';

class SupabaseBusinessManagementRepository implements BusinessManagementRepository {
  SupabaseBusinessManagementRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<List<MyBusiness>> myBusinesses() => guard(() async {
    final rows = await _client.rpc<List<dynamic>>('get_my_businesses');
    return [
      for (final r in rows.cast<Map<String, dynamic>>())
        MyBusiness(
          id: r['id'] as String,
          name: r['name'] as String,
          categoryName: r['category_name'] as String,
          categoryIcon: r['category_icon'] as String,
          categoryColor: r['category_color'] as String,
          city: r['city_name'] as String?,
          district: r['district_name'] as String?,
          status: BusinessStatus.parse(r['status'] as String),
          verification: VerificationStatus.values.byName(r['verification_status'] as String),
          moderationNote: r['moderation_note'] as String?,
          averageRating: (r['average_rating'] as num).toDouble(),
          reviewCount: r['review_count'] as int,
        ),
    ];
  });

  @override
  Future<ManagedBusiness> load(String id) => guard(() async {
    final j = await _client.rpc<Map<String, dynamic>?>('get_business_for_edit', params: {'p_business_id': id});
    if (j == null) throw const NotFoundFailure('İşletme bulunamadı.');
    List<Map<String, dynamic>> list(String key) => (j[key] as List).cast<Map<String, dynamic>>();
    final lat = j['latitude'] as num?, lng = j['longitude'] as num?;
    return ManagedBusiness(
      id: j['id'] as String,
      version: j['version'] as int,
      name: j['name'] as String,
      description: j['description'] as String?,
      categoryId: j['category_id'] as String?,
      hometownCityId: j['hometown_city_id'] as int?,
      hometownDistrictId: j['hometown_district_id'] as int?,
      cityId: j['city_id'] as int?,
      districtId: j['district_id'] as int?,
      neighborhood: j['neighborhood'] as String?,
      address: j['address'] as String?,
      location: lat == null || lng == null ? null : GeoPoint(lat.toDouble(), lng.toDouble()),
      phone: j['phone'] as String?,
      whatsapp: j['whatsapp'] as String?,
      website: j['website'] as String?,
      instagram: j['instagram'] as String?,
      status: BusinessStatus.parse(j['status'] as String),
      verification: VerificationStatus.values.byName(j['verification_status'] as String),
      moderationNote: j['moderation_note'] as String?,
      workingHours: [for (final h in list('working_hours')) WorkingDayDto.fromJson(h).toEntity()],
      services: [for (final s in list('services')) ServiceDto.fromJson(s).toEntity()],
      campaigns: [for (final c in list('campaigns')) CampaignDto.fromJson(c).toEntity()],
      images: [
        for (final i in list('images'))
          ManagedImage(
            id: i['id'] as String,
            kind: BusinessImageKind.values.byName(i['kind'] as String),
            thumbnailPath: i['thumbnail_path'] as String,
            storagePath: i['storage_path'] as String,
            moderation: i['moderation_status'] as String,
          ),
      ],
    );
  });

  @override
  Future<ManagedBusiness> saveDetails(ManagedBusiness b) async {
    String? text(String? v) => (v ?? '').trim().isEmpty ? null : v!.trim();
    final values = {
      'name': b.name.trim(),
      'description': text(b.description),
      'category_id': b.categoryId,
      'hometown_city_id': b.hometownCityId,
      'hometown_district_id': b.hometownDistrictId,
      'city_id': b.cityId,
      'district_id': b.districtId,
      'neighborhood': text(b.neighborhood),
      'address': text(b.address),
      'location': b.location == null ? null : 'SRID=4326;POINT(${b.location!.longitude} ${b.location!.latitude})',
      'phone': b.phone,
      'whatsapp': b.whatsapp,
      'website': text(b.website),
      'instagram': text(b.instagram),
    };
    final id = await guard(() async {
      if (b.id == null) {
        return (await _client.from('businesses').insert(values).select('id').single())['id'] as String;
      }
      final updated = await _client
          .from('businesses')
          .update(values)
          .eq('id', b.id!)
          .eq('version', b.version)
          .select('id');
      if (updated.isEmpty) throw const ConflictFailure();
      return b.id!;
    });
    return load(id);
  }

  @override
  Future<void> saveWorkingHours(String businessId, List<WorkingDay> hours) => guard(
    () => _client.rpc<void>(
      'replace_working_hours',
      params: {
        'p_business_id': businessId,
        'p_hours': [for (final h in hours) WorkingDayDto.fromEntity(h).toJson()],
      },
    ),
  );

  @override
  Future<void> addService(String businessId, String name, {num? priceFrom, num? priceTo}) => guard(
    () => _client.from('business_services').insert({
      'business_id': businessId,
      'name': name.trim(),
      'price_from': priceFrom,
      'price_to': priceTo,
    }),
  );

  @override
  Future<void> deleteService(String serviceId) =>
      guard(() => _client.from('business_services').delete().eq('id', serviceId));

  @override
  Future<void> addImage(String businessId, BusinessImageKind kind, ProcessedImage image) =>
      ImageUploader(_client).uploadBusinessImage(businessId, kind.name, image);

  @override
  Future<void> deleteImage(ManagedImage image) => guard(() async {
    await _client.from('business_images').delete().eq('id', image.id);
    await _client.storage.from('business-images').remove([image.storagePath, image.thumbnailPath]);
  });

  @override
  Future<void> addCampaign(
    String businessId, {
    required String title,
    String? description,
    num? discount,
    required DateTime endsAt,
  }) => guard(
    () => _client.from('campaigns').insert({
      'business_id': businessId,
      'title': title.trim(),
      'description': (description ?? '').trim().isEmpty ? null : description!.trim(),
      'discount_percentage': discount,
      'ends_at': endsAt.toUtc().toIso8601String(),
    }),
  );

  @override
  Future<void> setCampaignStatus(String campaignId, CampaignStatus status) =>
      guard(() => _client.from('campaigns').update({'status': status.name}).eq('id', campaignId));

  @override
  Future<void> deleteCampaign(String campaignId) =>
      guard(() => _client.from('campaigns').delete().eq('id', campaignId));

  @override
  Future<void> submit(String businessId) =>
      guard(() => _client.rpc<dynamic>('submit_business', params: {'p_business_id': businessId}));

  @override
  Future<void> requestVerification(String businessId) =>
      guard(() => _client.rpc<void>('request_business_verification', params: {'p_business_id': businessId}));

  @override
  Future<void> archive(String businessId) =>
      guard(() => _client.rpc<void>('archive_business', params: {'p_business_id': businessId}));

  @override
  Future<BusinessStatistics> statistics(String businessId) => guard(() async {
    final j = await _client.rpc<Map<String, dynamic>>('get_business_statistics', params: {'p_business_id': businessId});
    final events = (j['events'] as Map).cast<String, dynamic>();
    return BusinessStatistics(
      favorites: j['favorites'] as int,
      events: {for (final e in BusinessEvent.values) e: (events[e.code] as num?)?.toInt() ?? 0},
    );
  });
}
