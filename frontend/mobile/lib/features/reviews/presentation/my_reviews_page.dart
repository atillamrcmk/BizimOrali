import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/feedback.dart';
import '../../../shared/widgets/rating.dart';
import '../domain/review.dart';
import 'reviews_controller.dart';

class MyReviewsPage extends ConsumerWidget {
  const MyReviewsPage({super.key});

  Future<void> _delete(BuildContext context, WidgetRef ref, MyReview r) async {
    if (!await confirm(
      context,
      title: 'Yorumu sil',
      message: '${r.businessName} için yazdığın yorum kalıcı olarak silinir.',
      action: 'Sil',
      destructive: true,
    )) {
      return;
    }
    try {
      await ref.read(reviewRepositoryProvider).delete(r.id);
      refreshReviews(ref, r.businessId);
    } catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Yorumlarım')),
    body: switch (ref.watch(myReviewsProvider)) {
      AsyncData(:final value) when value.isEmpty => const StateMessage(
        icon: Icons.rate_review_outlined,
        title: 'Henüz yorum yazmadın',
        message: 'Bir işletmenin sayfasından deneyimini paylaşabilirsin.',
      ),
      AsyncData(:final value) => ListView.separated(
        padding: const EdgeInsets.all(Gap.page),
        itemCount: value.length,
        separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
        itemBuilder: (context, i) {
          final r = value[i];
          return Card(
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: () => context.push('/business/${r.businessId}'),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Gap.lg, Gap.lg, Gap.sm, Gap.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.businessName, style: context.text.titleSmall),
                    const SizedBox(height: Gap.xs),
                    Row(
                      children: [
                        Stars(value: r.rating.toDouble(), size: 16),
                        const SizedBox(width: Gap.sm),
                        Text(formatRelativeDate(r.createdAt), style: context.text.bodySmall),
                      ],
                    ),
                    if ((r.comment ?? '').isNotEmpty) ...[const SizedBox(height: Gap.sm), Text(r.comment!)],
                    if (!r.isPublished) ...[
                      const SizedBox(height: Gap.sm),
                      Text(
                        'Yayından kaldırıldı',
                        style: context.text.labelMedium?.copyWith(color: context.scheme.error),
                      ),
                    ],
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (r.isPublished)
                          TextButton(
                            onPressed: () => context.push('/business/${r.businessId}/review', extra: r),
                            child: const Text('Düzenle'),
                          ),
                        TextButton(
                          onPressed: () => _delete(context, ref, r),
                          style: TextButton.styleFrom(foregroundColor: context.scheme.error),
                          child: const Text('Sil'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
      AsyncError(:final error) => StateMessage.failure(error, onRetry: () => ref.invalidate(myReviewsProvider)),
      _ => const Center(child: CircularProgressIndicator()),
    },
  );
}
