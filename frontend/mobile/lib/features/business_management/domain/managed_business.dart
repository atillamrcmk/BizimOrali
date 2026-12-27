import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/services/image_service.dart';
import '../../../core/utils/geo.dart';
import '../../business/domain/business.dart';

part 'managed_business.freezed.dart';

enum BusinessStatus {
  draft('Taslak'),
  pendingReview('İncelemede'),
  approved('Yayında'),
  rejected('Reddedildi'),
  suspended('Askıya alındı'),
  archived('Arşivlendi');

  const BusinessStatus(this.label);
  final String label;

  static BusinessStatus parse(String code) => switch (code) {
    'pending_review' => pendingReview,
    _ => values.byName(code),
  };
  bool get canSubmit => this == draft || this == rejected;
}

enum VerificationStatus {
  unverified('Doğrulanmadı'),
  pending('Doğrulama bekliyor'),
  verified('Doğrulandı'),
  rejected('Doğrulama reddedildi');

  const VerificationStatus(this.label);
  final String label;
}

@freezed
abstract class MyBusiness with _$MyBusiness {
  const factory MyBusiness({
    required String id,
    required String name,
    required String categoryName,
    required String categoryIcon,
    required String categoryColor,
    String? city,
    String? district,
    required BusinessStatus status,
    required VerificationStatus verification,
    String? moderationNote,
    @Default(0) double averageRating,
    @Default(0) int reviewCount,
  }) = _MyBusiness;
}

enum BusinessImageKind { logo, cover, gallery }

@freezed
abstract class ManagedImage with _$ManagedImage {
  const factory ManagedImage({
    required String id,
    required BusinessImageKind kind,
    required String thumbnailPath,
    required String storagePath,

    /// pending | approved | rejected
    required String moderation,
  }) = _ManagedImage;
}

/// Formda düzenlenen işletme. [id] null ise henüz kaydedilmemiştir.
@freezed
abstract class ManagedBusiness with _$ManagedBusiness {
  const ManagedBusiness._();
  const factory ManagedBusiness({
    String? id,
    @Default(1) int version,
    @Default('') String name,
    String? description,
    String? categoryId,
    int? hometownCityId,
    int? hometownDistrictId,
    int? cityId,
    int? districtId,
    String? neighborhood,
    String? address,
    GeoPoint? location,
    String? phone,
    String? whatsapp,
    String? website,
    String? instagram,
    @Default(BusinessStatus.draft) BusinessStatus status,
    @Default(VerificationStatus.unverified) VerificationStatus verification,
    String? moderationNote,
    @Default([]) List<WorkingDay> workingHours,
    @Default([]) List<ServiceItem> services,
    @Default([]) List<ManagedImage> images,
    @Default([]) List<Campaign> campaigns,
  }) = _ManagedBusiness;

  /// Başvuru için eksik kalan alanlar; aynı kontrol sunucuda submit_business içinde de yapılır.
  List<String> get missingFields => [
    if (name.trim().length < 2) 'İşletme adı',
    if (categoryId == null) 'Kategori',
    if (cityId == null || districtId == null) 'İl ve ilçe',
    if ((address ?? '').trim().isEmpty) 'Açık adres',
    if (location == null) 'Haritada konum',
    if (phone == null) 'Telefon',
  ];
}

class BusinessStatistics {
  const BusinessStatistics({required this.favorites, required this.events});
  final int favorites;
  final Map<BusinessEvent, int> events;
}

abstract interface class BusinessManagementRepository {
  Future<List<MyBusiness>> myBusinesses();
  Future<ManagedBusiness> load(String id);

  /// Temel alanları kaydeder. Kayıt başka yerde değiştiyse [ConflictFailure] fırlatır.
  Future<ManagedBusiness> saveDetails(ManagedBusiness business);
  Future<void> saveWorkingHours(String businessId, List<WorkingDay> hours);
  Future<void> addService(String businessId, String name, {num? priceFrom, num? priceTo});
  Future<void> deleteService(String serviceId);
  Future<void> addImage(String businessId, BusinessImageKind kind, ProcessedImage image);
  Future<void> deleteImage(ManagedImage image);
  Future<void> addCampaign(
    String businessId, {
    required String title,
    String? description,
    num? discount,
    required DateTime endsAt,
  });
  Future<void> setCampaignStatus(String campaignId, CampaignStatus status);
  Future<void> deleteCampaign(String campaignId);
  Future<void> submit(String businessId);
  Future<void> requestVerification(String businessId);
  Future<void> archive(String businessId);
  Future<BusinessStatistics> statistics(String businessId);
}
