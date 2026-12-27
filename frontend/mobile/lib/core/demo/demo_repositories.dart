import 'dart:async';
import 'dart:math';

import '../../features/auth/domain/auth.dart';
import '../../features/business/domain/business.dart';
import '../../features/business_management/domain/managed_business.dart';
import '../../features/favorites/domain/favorite_repository.dart';
import '../../features/profile/domain/profile.dart';
import '../../features/reference/domain/reference.dart';
import '../../features/reports/domain/report.dart';
import '../../features/reviews/domain/review.dart';
import '../errors/failure.dart';
import '../services/image_service.dart';
import '../utils/formatters.dart';
import '../utils/geo.dart';
import 'demo_store.dart';

/// Demo modu: domain arayüzlerinin bellekte çalışan karşılıkları.
/// Bağlı modda hiçbir yol buraya düşmez (bkz. app/providers.dart).

const _noPhotos = StorageFailure('Fotoğraf yükleme demo modunda kapalıdır.');

class DemoReferenceRepository implements ReferenceRepository {
  DemoReferenceRepository(this._db);
  final DemoStore _db;

  @override
  Future<List<City>> cities() async {
    await _db.ready();
    return [..._db.cities]..sort((a, b) => normalizeTr(a.name).compareTo(normalizeTr(b.name)));
  }

  @override
  Future<List<District>> districts(int cityId) async {
    await _db.ready();
    return _db.districts.where((d) => d.cityId == cityId).toList();
  }

  @override
  Future<List<Category>> categories() async {
    await _db.ready();
    return _db.categories;
  }
}

class DemoBusinessRepository implements BusinessRepository {
  DemoBusinessRepository(this._db);
  final DemoStore _db;
  final List<String> _recent = [];

  bool _matches(BusinessDetail d, BusinessQuery q) {
    final s = d.summary, p = _db.places[d.summary.id]!;
    final parent = _db.category(s.categoryId).parentId;
    final haystack = normalizeTr(
      '${s.name} ${d.description} ${s.categoryName} ${d.services.map((e) => e.name).join(' ')}',
    );
    return normalizeTr(q.text).split(RegExp(r'\s+')).every(haystack.contains) &&
        (q.categoryId == null || q.categoryId == s.categoryId || q.categoryId == parent) &&
        (q.hometownCityId == null || q.hometownCityId == p.hometownCityId) &&
        (q.hometownDistrictId == null || q.hometownDistrictId == p.hometownDistrictId) &&
        (q.cityId == null || q.cityId == p.cityId) &&
        (q.districtId == null || q.districtId == p.districtId) &&
        (q.minimumRating == null || s.averageRating >= q.minimumRating!) &&
        (!q.verifiedOnly || s.isVerified) &&
        (!q.hasCampaign || s.campaignTitle != null) &&
        (q.origin == null || q.radiusMeters == null || q.origin!.distanceTo(s.location) <= q.radiusMeters!);
  }

  @override
  Future<BusinessPage> search(BusinessQuery q, {String? cursor, int limit = 20}) async {
    await _db.ready();
    final items = [
      for (final d in _db.businesses.values)
        if (_matches(d, q)) _db.live(d).copyWith(distanceMeters: q.origin?.distanceTo(d.summary.location)),
    ].where((s) => !q.openNow || s.isOpen == true).toList();
    double score(BusinessSummary s) =>
        (s.distanceMeters == null ? 0 : 35 / (1 + s.distanceMeters! / 5000)) +
        30 * ((s.averageRating * s.reviewCount + 17.5) / (s.reviewCount + 5) - 1) / 4 +
        (q.preferredHometownCityId != null && _db.places[s.id]!.hometownCityId == q.preferredHometownCityId ? 15 : 0) +
        10 * min(log(1 + s.reviewCount) / log(101), 1) +
        (s.isVerified ? 10 : 0);
    final sort = q.origin == null && q.sort == BusinessSort.nearest ? BusinessSort.recommended : q.sort;
    items.sort((a, b) {
      final c = switch (sort) {
        BusinessSort.nearest => a.distanceMeters!.compareTo(b.distanceMeters!),
        BusinessSort.highestRated => b.averageRating.compareTo(a.averageRating),
        BusinessSort.mostReviewed => b.reviewCount.compareTo(a.reviewCount),
        BusinessSort.newest => _db.createdAt[b.id]!.compareTo(_db.createdAt[a.id]!),
        BusinessSort.recommended => score(b).compareTo(score(a)),
      };
      return c != 0 ? c : a.id.compareTo(b.id);
    });
    final start = int.tryParse(cursor ?? '') ?? 0;
    final end = min(start + limit, items.length);
    return BusinessPage(items: items.sublist(start, end), nextCursor: end < items.length ? '$end' : null);
  }

  @override
  Future<List<BusinessSummary>> inBounds(
    GeoBounds bounds, {
    String? categoryId,
    int? hometownCityId,
    GeoPoint? origin,
    double? radiusMeters,
  }) async {
    final page = await search(
      BusinessQuery(categoryId: categoryId, hometownCityId: hometownCityId, origin: origin, radiusMeters: radiusMeters),
      limit: 500,
    );
    return page.items.where((b) => bounds.contains(b.latitude, b.longitude)).toList();
  }

  @override
  Future<BusinessDetail> details(String id, {GeoPoint? origin}) async {
    await _db.ready();
    final d = _db.businesses[id];
    if (d == null) throw const NotFoundFailure();
    _recent
      ..remove(id)
      ..insert(0, id);
    return d.copyWith(summary: _db.live(d).copyWith(distanceMeters: origin?.distanceTo(d.summary.location)));
  }

  @override
  List<BusinessSummary> recentlyViewed() => [for (final id in _recent.take(10)) _db.businesses[id]!.summary];

  @override
  Future<void> track(String id, BusinessEvent event) async {}
}

class DemoFavoriteRepository implements FavoriteRepository {
  DemoFavoriteRepository(this._db);
  final DemoStore _db;

  @override
  Future<List<BusinessSummary>> list() async {
    await _db.ready();
    return [for (final id in _db.favorites.reversed) _db.live(_db.businesses[id]!)];
  }

  @override
  Future<void> add(String businessId) async {
    _db.requireUser();
    if (!_db.favorites.contains(businessId)) _db.favorites.add(businessId);
  }

  @override
  Future<void> remove(String businessId) async => _db.favorites.remove(businessId);
}

class DemoReviewRepository implements ReviewRepository {
  DemoReviewRepository(this._db);
  final DemoStore _db;

  @override
  Future<List<Review>> list(
    String businessId, {
    ReviewSort sort = ReviewSort.newest,
    bool withPhotos = false,
    int offset = 0,
  }) async {
    await _db.ready();
    final items = [...?_db.reviews[businessId]?.where((r) => !withPhotos || r.images.isNotEmpty)];
    items.sort((a, b) {
      final c = switch (sort) {
        ReviewSort.newest => 0,
        ReviewSort.highest => b.rating.compareTo(a.rating),
        ReviewSort.lowest => a.rating.compareTo(b.rating),
      };
      return c != 0 ? c : b.createdAt.compareTo(a.createdAt);
    });
    return items.skip(offset).take(ReviewRepository.pageSize).toList();
  }

  @override
  Future<List<MyReview>> mine() async => [
    for (final e in _db.reviews.entries)
      for (final r in e.value.where((r) => r.isMine))
        MyReview(
          id: r.id,
          businessId: e.key,
          businessName: _db.businesses[e.key]!.summary.name,
          rating: r.rating,
          comment: r.comment,
          isPublished: true,
          createdAt: r.createdAt,
        ),
  ];

  @override
  Future<String> save({required String businessId, String? reviewId, required int rating, String? comment}) async {
    _db.requireUser();
    final list = _db.reviews[businessId]!;
    final index = list.indexWhere((r) => r.isMine);
    if (reviewId == null && index >= 0) throw const ConflictFailure('Bu işletmeye zaten yorum yaptın.');
    final review = Review(
      id: reviewId ?? _db.newId(),
      rating: rating,
      comment: comment,
      createdAt: DateTime.now(),
      authorName: _db.profile.displayName,
      isMine: true,
    );
    index >= 0 ? list[index] = review : list.insert(0, review);
    _db.refreshRating(businessId);
    return review.id;
  }

  @override
  Future<void> delete(String reviewId) async {
    for (final e in _db.reviews.entries) {
      if (e.value.any((r) => r.id == reviewId && r.isMine)) {
        e.value.removeWhere((r) => r.id == reviewId);
        _db.refreshRating(e.key);
      }
    }
  }

  @override
  Future<void> addImage(String reviewId, ProcessedImage image) async => throw _noPhotos;

  @override
  Future<void> saveReply({
    required String reviewId,
    required String businessId,
    String? replyId,
    required String content,
  }) async => throw const AuthorizationFailure();
}

class DemoAuthRepository implements AuthRepository {
  DemoAuthRepository(this._db);
  final DemoStore _db;
  final _changes = StreamController<AuthUser?>.broadcast();
  static const _user = AuthUser(id: 'demo', email: 'demo@bizimorali.test');

  @override
  AuthUser? get currentUser => _db.signedIn ? _user : null;
  @override
  Stream<AuthUser?> get changes => _changes.stream;
  @override
  Stream<void> get passwordRecovery => const Stream.empty();

  void _set({required bool signedIn}) {
    _db.signedIn = signedIn;
    _changes.add(currentUser);
  }

  @override
  Future<void> signIn(String email, String password) async => _set(signedIn: true);

  @override
  Future<SignUpResult> signUp(String email, String password, String displayName) async {
    _db.profile = _db.profile.copyWith(displayName: displayName.trim());
    _set(signedIn: true);
    return SignUpResult.signedIn;
  }

  @override
  Future<void> signInWithGoogle() async => throw const ValidationFailure('Google girişi demo modunda kapalıdır.');
  @override
  Future<void> sendPasswordReset(String email) async =>
      throw const ValidationFailure('Demo modunda e-posta gönderilmez.');
  @override
  Future<void> updatePassword(String password) async {}

  @override
  Future<void> signOut() async {
    _db.favorites.clear();
    _set(signedIn: false);
  }

  @override
  Future<void> deleteAccount() async {
    for (final e in _db.reviews.entries) {
      e.value.removeWhere((r) => r.isMine);
      _db.refreshRating(e.key);
    }
    _db.managed.clear();
    _db.profile = const Profile(id: 'demo', displayName: 'Demo Kullanıcı');
    await signOut();
  }
}

class DemoProfileRepository implements ProfileRepository {
  DemoProfileRepository(this._db);
  final DemoStore _db;

  @override
  Future<Profile> get() async => _db.profile;
  @override
  Future<Profile> update(Profile profile) async => _db.profile = profile;
  @override
  Future<Profile> changeAvatar(Profile profile, ProcessedImage image) async => throw _noPhotos;
}

class DemoReportRepository implements ReportRepository {
  DemoReportRepository(this._db);
  final DemoStore _db;

  @override
  Future<void> submit(ReportTarget target, ReportReason reason, String? description) async => _db.requireUser();
}

class DemoBusinessManagementRepository implements BusinessManagementRepository {
  DemoBusinessManagementRepository(this._db);
  final DemoStore _db;

  ManagedBusiness _get(String id) => _db.managed[id] ?? (throw const NotFoundFailure('İşletme bulunamadı.'));
  void _update(String id, ManagedBusiness Function(ManagedBusiness b) change) => _db.managed[id] = change(_get(id));

  @override
  Future<List<MyBusiness>> myBusinesses() async => [
    for (final b in _db.managed.values)
      MyBusiness(
        id: b.id!,
        name: b.name,
        categoryName: _db.category(b.categoryId!).name,
        categoryIcon: _db.category(b.categoryId!).iconKey,
        categoryColor: _db.category(b.categoryId!).colorKey,
        city: b.cityId == null ? null : _db.city(b.cityId!).name,
        district: b.districtId == null ? null : _db.district(b.districtId!).name,
        status: b.status,
        verification: b.verification,
      ),
  ];

  @override
  Future<ManagedBusiness> load(String id) async => _get(id);

  @override
  Future<ManagedBusiness> saveDetails(ManagedBusiness business) async {
    _db.requireUser();
    final saved = business.copyWith(id: business.id ?? _db.newId(), version: business.version + 1);
    return _db.managed[saved.id!] = saved;
  }

  @override
  Future<void> saveWorkingHours(String businessId, List<WorkingDay> hours) async =>
      _update(businessId, (b) => b.copyWith(workingHours: hours));

  @override
  Future<void> addService(String businessId, String name, {num? priceFrom, num? priceTo}) async => _update(
    businessId,
    (b) => b.copyWith(
      services: [
        ...b.services,
        ServiceItem(id: _db.newId(), name: name, priceFrom: priceFrom, priceTo: priceTo),
      ],
    ),
  );

  @override
  Future<void> deleteService(String serviceId) async {
    for (final id in _db.managed.keys.toList()) {
      _update(id, (b) => b.copyWith(services: b.services.where((s) => s.id != serviceId).toList()));
    }
  }

  @override
  Future<void> addImage(String businessId, BusinessImageKind kind, ProcessedImage image) async => throw _noPhotos;
  @override
  Future<void> deleteImage(ManagedImage image) async {}

  @override
  Future<void> addCampaign(
    String businessId, {
    required String title,
    String? description,
    num? discount,
    required DateTime endsAt,
  }) async => _update(
    businessId,
    (b) => b.copyWith(
      campaigns: [
        Campaign(
          id: _db.newId(),
          title: title,
          description: description,
          discountPercentage: discount,
          startsAt: DateTime.now(),
          endsAt: endsAt,
        ),
        ...b.campaigns,
      ],
    ),
  );

  void _mapCampaigns(List<Campaign> Function(List<Campaign>) change) {
    for (final id in _db.managed.keys.toList()) {
      _update(id, (b) => b.copyWith(campaigns: change(b.campaigns)));
    }
  }

  @override
  Future<void> setCampaignStatus(String campaignId, CampaignStatus status) async =>
      _mapCampaigns((list) => [for (final c in list) c.id == campaignId ? c.copyWith(status: status) : c]);
  @override
  Future<void> deleteCampaign(String campaignId) async =>
      _mapCampaigns((list) => list.where((c) => c.id != campaignId).toList());

  @override
  Future<void> submit(String businessId) async {
    if (_get(businessId).missingFields.isNotEmpty) {
      throw const ValidationFailure('Başvuru için adres, konum ve telefon bilgilerini tamamla.');
    }
    _update(businessId, (b) => b.copyWith(status: BusinessStatus.pendingReview));
  }

  @override
  Future<void> requestVerification(String businessId) async =>
      throw const ValidationFailure('İşletmenin şu anki durumunda bu işlem yapılamaz.');
  @override
  Future<void> archive(String businessId) async => _db.managed.remove(businessId);
  @override
  Future<BusinessStatistics> statistics(String businessId) async => const BusinessStatistics(favorites: 0, events: {});
}
