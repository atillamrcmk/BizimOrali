import '../../../core/storage/local_store.dart';
import '../domain/business.dart';
import 'business_dto.dart';

/// Son görüntülenen işletmeler (en fazla 10). Hesaba özel sayılır, çıkışta silinir.
class RecentBusinesses {
  RecentBusinesses(this._store);
  final LocalStore _store;
  static const _key = '${LocalStore.userPrefix}recent_businesses';

  List<BusinessSummary> read() => switch (_store.getJson(_key)) {
    final List<dynamic> list => [
      for (final e in list) BusinessCardDto.fromJson((e as Map).cast<String, dynamic>()).toEntity(),
    ],
    _ => const [],
  };

  Future<void> add(BusinessSummary business) => _store.setJson(_key, [
    for (final b in [business, ...read().where((b) => b.id != business.id)].take(10))
      BusinessCardDto.fromEntity(b).toJson(),
  ]);
}
