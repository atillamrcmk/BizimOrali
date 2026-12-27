import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/failure.dart';
import '../../../core/errors/failure_mapper.dart';
import '../../business/data/supabase_business_repository.dart';
import '../../business/domain/business.dart';
import '../domain/favorite_repository.dart';

class SupabaseFavoriteRepository implements FavoriteRepository {
  SupabaseFavoriteRepository(this._client);
  final SupabaseClient _client;

  @override
  Future<List<BusinessSummary>> list() => guard(
    () async => businessCardsFromRows(await _client.rpc<List<dynamic>>('get_my_favorites', params: {'p_limit': 100})),
  );

  @override
  Future<void> add(String businessId) async {
    try {
      await guard(() => _client.from('favorites').insert({'business_id': businessId}));
    } on ConflictFailure {
      // Zaten favoride: istenen sonuç gerçekleşmiş durumda.
    }
  }

  @override
  Future<void> remove(String businessId) =>
      guard(() => _client.from('favorites').delete().eq('business_id', businessId));
}
