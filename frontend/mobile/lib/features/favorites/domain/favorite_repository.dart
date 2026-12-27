import '../../business/domain/business.dart';

abstract interface class FavoriteRepository {
  Future<List<BusinessSummary>> list();
  Future<void> add(String businessId);
  Future<void> remove(String businessId);
}
