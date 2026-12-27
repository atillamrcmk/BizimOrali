import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../business/presentation/business_providers.dart';
import '../domain/review.dart';

class ReviewsState {
  const ReviewsState({this.items = const [], this.hasMore = false, this.isLoadingMore = false});
  final List<Review> items;
  final bool hasMore;
  final bool isLoadingMore;
}

typedef ReviewsKey = ({String businessId, ReviewSort sort, bool withPhotos});

class ReviewsController extends AsyncNotifier<ReviewsState> {
  ReviewsController(this.key);
  final ReviewsKey key;

  Future<List<Review>> _load(int offset) => ref
      .read(reviewRepositoryProvider)
      .list(key.businessId, sort: key.sort, withPhotos: key.withPhotos, offset: offset);

  @override
  Future<ReviewsState> build() async {
    ref.watch(currentUserProvider); // "benim yorumum" bilgisi hesaba bağlıdır
    final items = await _load(0);
    return ReviewsState(items: items, hasMore: items.length == ReviewRepository.pageSize);
  }

  Future<void> loadMore() async {
    final s = state.value;
    if (s == null || !s.hasMore || s.isLoadingMore) return;
    state = AsyncData(ReviewsState(items: s.items, hasMore: true, isLoadingMore: true));
    try {
      final next = await _load(s.items.length);
      if (!ref.mounted) return;
      final known = {for (final r in s.items) r.id};
      state = AsyncData(
        ReviewsState(
          items: [...s.items, ...next.where((r) => !known.contains(r.id))],
          hasMore: next.length == ReviewRepository.pageSize,
        ),
      );
    } catch (_) {
      if (ref.mounted) state = AsyncData(ReviewsState(items: s.items, hasMore: true));
      rethrow;
    }
  }
}

final reviewsProvider = AsyncNotifierProvider.autoDispose.family<ReviewsController, ReviewsState, ReviewsKey>(
  ReviewsController.new,
);

final myReviewsProvider = FutureProvider.autoDispose<List<MyReview>>((ref) async {
  if (ref.watch(currentUserProvider) == null) return const [];
  return ref.watch(reviewRepositoryProvider).mine();
});

/// Yorum değişince puanı gösteren her yer tazelenir.
void refreshReviews(WidgetRef ref, String businessId) {
  ref
    ..invalidate(reviewsProvider)
    ..invalidate(myReviewsProvider)
    ..invalidate(businessDetailProvider(businessId));
}
