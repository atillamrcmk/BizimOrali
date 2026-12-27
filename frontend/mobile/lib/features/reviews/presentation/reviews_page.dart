import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/feedback.dart';
import '../../business/presentation/business_providers.dart';
import '../domain/review.dart';
import 'review_form_page.dart';
import 'review_widgets.dart';
import 'reviews_controller.dart';

class ReviewsPage extends ConsumerStatefulWidget {
  const ReviewsPage({super.key, required this.businessId});
  final String businessId;

  @override
  ConsumerState<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends ConsumerState<ReviewsPage> {
  ReviewSort _sort = ReviewSort.newest;
  bool _withPhotos = false;

  ReviewsKey get _key => (businessId: widget.businessId, sort: _sort, withPhotos: _withPhotos);

  @override
  Widget build(BuildContext context) {
    final reviews = ref.watch(reviewsProvider(_key));
    final detail = ref.watch(businessDetailProvider(widget.businessId)).value;
    final items = reviews.value?.items ?? const <Review>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Yorumlar')),
      floatingActionButton: detail == null || detail.isMember
          ? null
          : FloatingActionButton.extended(
              onPressed: () => openReviewForm(context, ref, widget.businessId),
              icon: const Icon(Icons.edit_rounded),
              label: const Text('Yorum yaz'),
            ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(businessDetailProvider(widget.businessId));
          return ref.refresh(reviewsProvider(_key).future);
        },
        child: NotificationListener<ScrollEndNotification>(
          onNotification: (n) {
            if (n.metrics.axis == Axis.vertical && n.metrics.extentAfter < 400) {
              ref.read(reviewsProvider(_key).notifier).loadMore().catchError((Object e) {
                if (context.mounted) showFailure(context, e);
              });
            }
            return false;
          },
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 96),
            children: [
              if (detail != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(detail.summary.name, style: context.text.titleMedium),
                      const SizedBox(height: Gap.md),
                      RatingOverview(summary: detail.ratingSummary),
                    ],
                  ),
                ),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: Gap.page),
                child: Row(
                  spacing: Gap.sm,
                  children: [
                    FilterChip(
                      label: const Text('Tümü'),
                      selected: !_withPhotos,
                      onSelected: (_) => setState(() => _withPhotos = false),
                    ),
                    FilterChip(
                      label: const Text('Fotoğraflı'),
                      selected: _withPhotos,
                      onSelected: (v) => setState(() => _withPhotos = v),
                    ),
                    const SizedBox(height: 28, child: VerticalDivider()),
                    for (final s in ReviewSort.values)
                      ChoiceChip(
                        label: Text(s.label),
                        selected: _sort == s,
                        onSelected: (_) => setState(() => _sort = s),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: Gap.sm),
              if (reviews.hasError && !reviews.isLoading)
                StateMessage.failure(reviews.error!, onRetry: () => ref.invalidate(reviewsProvider(_key)))
              else if (!reviews.hasValue)
                const Padding(
                  padding: EdgeInsets.all(Gap.xxl),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (items.isEmpty)
                StateMessage(
                  icon: Icons.rate_review_outlined,
                  title: _withPhotos ? 'Fotoğraflı yorum yok' : 'Henüz yorum yok',
                  message: _withPhotos ? null : 'Bu işletmeye gittiysen ilk yorumu sen yaz.',
                )
              else
                for (final r in items) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(Gap.page, Gap.lg, Gap.sm, Gap.lg),
                    child: ReviewTile(
                      review: r,
                      businessId: widget.businessId,
                      businessName: detail?.summary.name ?? '',
                      canReply: detail?.isMember ?? false,
                    ),
                  ),
                  const Divider(indent: Gap.page, endIndent: Gap.page),
                ],
              if (reviews.value?.isLoadingMore ?? false)
                const Padding(
                  padding: EdgeInsets.all(Gap.lg),
                  child: Center(child: CircularProgressIndicator()),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
