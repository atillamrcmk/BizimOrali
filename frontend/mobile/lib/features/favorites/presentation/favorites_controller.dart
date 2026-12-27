import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../business/domain/business.dart';

class FavoritesController extends AsyncNotifier<List<BusinessSummary>> {
  @override
  Future<List<BusinessSummary>> build() async {
    if (ref.watch(currentUserProvider) == null) return const [];
    return ref.watch(favoriteRepositoryProvider).list();
  }

  /// Kalp hemen değişir; sunucu reddederse eski hâline döner ve hata çağırana iletilir.
  Future<bool> toggle(BusinessSummary business) async {
    final before = await future;
    final wasFavorite = before.any((b) => b.id == business.id);
    state = AsyncData(wasFavorite ? before.where((b) => b.id != business.id).toList() : [business, ...before]);
    try {
      final repo = ref.read(favoriteRepositoryProvider);
      await (wasFavorite ? repo.remove(business.id) : repo.add(business.id));
      return !wasFavorite;
    } catch (_) {
      if (ref.mounted) state = AsyncData(before);
      rethrow;
    }
  }
}

final favoritesProvider = AsyncNotifierProvider<FavoritesController, List<BusinessSummary>>(FavoritesController.new);
final isFavoriteProvider = Provider.family<bool, String>(
  (ref, id) => ref.watch(favoritesProvider).value?.any((b) => b.id == id) ?? false,
);
