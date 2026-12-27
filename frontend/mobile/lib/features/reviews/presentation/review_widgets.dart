import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/feedback.dart';
import '../../../shared/widgets/rating.dart';
import '../../../shared/widgets/remote_image.dart';
import '../../business/domain/business.dart';
import '../../reports/domain/report.dart';
import '../../reports/presentation/report_sheet.dart';
import '../domain/review.dart';
import 'reviews_controller.dart';

class RatingOverview extends StatelessWidget {
  const RatingOverview({super.key, required this.summary});
  final RatingSummary summary;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Column(
        children: [
          Text(formatRating(summary.average), style: context.text.displaySmall),
          const SizedBox(height: 2),
          Stars(value: summary.average),
          const SizedBox(height: 4),
          Text('${summary.count} yorum', style: context.text.bodySmall),
        ],
      ),
      const SizedBox(width: Gap.xl),
      Expanded(
        child: Column(
          children: [
            for (var star = 5; star >= 1; star--)
              Semantics(
                label: '$star yıldız: ${summary.distribution[star] ?? 0} yorum',
                excludeSemantics: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      SizedBox(width: 16, child: Text('$star', style: context.text.labelMedium)),
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: summary.count == 0 ? 0 : (summary.distribution[star] ?? 0) / summary.count,
                            minHeight: 8,
                            color: context.colors.star,
                            backgroundColor: context.scheme.surfaceContainerHighest,
                          ),
                        ),
                      ),
                      SizedBox(
                        width: 32,
                        child: Text(
                          '${summary.distribution[star] ?? 0}',
                          textAlign: TextAlign.end,
                          style: context.text.labelMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    ],
  );
}

class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, this.path, this.size = 40});
  final String name;
  final String? path;
  final double size;

  @override
  Widget build(BuildContext context) => ClipOval(
    child: SizedBox.square(
      dimension: size,
      child: RemoteImage(
        bucket: ImageBucket.avatars,
        path: path,
        cacheWidth: 200,
        fallback: ColoredBox(
          color: context.colors.primaryLight,
          child: Center(
            child: Text(
              name.isEmpty ? '?' : name.characters.first.toUpperCase(),
              style: context.text.titleMedium?.copyWith(
                fontSize: size * 0.42,
                color: context.scheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class ReviewTile extends ConsumerWidget {
  const ReviewTile({
    super.key,
    required this.review,
    required this.businessId,
    this.businessName = '',
    this.canReply = false,
  });
  final Review review;
  final String businessId;
  final String businessName;

  /// Yetki kararı sunucudadır; bu yalnızca düğmenin görünürlüğüdür.
  final bool canReply;

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    if (!await confirm(
      context,
      title: 'Yorumu sil',
      message: 'Yorumun ve fotoğrafların kalıcı olarak silinir.',
      action: 'Sil',
      destructive: true,
    )) {
      return;
    }
    try {
      await ref.read(reviewRepositoryProvider).delete(review.id);
      refreshReviews(ref, businessId);
      if (context.mounted) showMessage(context, 'Yorumun silindi.');
    } catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  Future<void> _reply(BuildContext context, WidgetRef ref) async {
    final text = await showDialog<String>(
      context: context,
      builder: (_) => _ReplyDialog(initial: review.reply?.content ?? ''),
    );
    if (text == null) return;
    try {
      await ref
          .read(reviewRepositoryProvider)
          .saveReply(reviewId: review.id, businessId: businessId, replyId: review.reply?.id, content: text);
      refreshReviews(ref, businessId);
      if (context.mounted) showMessage(context, 'Yanıtın yayınlandı.');
    } catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final r = review;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UserAvatar(name: r.authorName, path: r.authorAvatarPath),
            const SizedBox(width: Gap.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(r.isMine ? '${r.authorName} (sen)' : r.authorName, style: context.text.titleSmall),
                  Text(
                    [
                      formatRelativeDate(r.createdAt),
                      if (r.authorHometown != null) hometownAdjective(r.authorHometown!),
                    ].join(' · '),
                    style: context.text.bodySmall,
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Yorum seçenekleri',
              onSelected: (v) => switch (v) {
                'edit' => context.push(
                  '/business/$businessId/review',
                  extra: MyReview(
                    id: r.id,
                    businessId: businessId,
                    businessName: businessName,
                    rating: r.rating,
                    comment: r.comment,
                    isPublished: true,
                    createdAt: r.createdAt,
                  ),
                ),
                'delete' => _delete(context, ref),
                'reply' => _reply(context, ref),
                _ => showReportSheet(
                  context,
                  ref,
                  target: ReportTarget.review(r.id),
                  title: 'Yorumu bildir',
                  reasons: ReportReason.forReview,
                ),
              },
              itemBuilder: (_) => [
                if (r.isMine) ...[
                  const PopupMenuItem(value: 'edit', child: Text('Düzenle')),
                  const PopupMenuItem(value: 'delete', child: Text('Sil')),
                ] else
                  const PopupMenuItem(value: 'report', child: Text('Yorumu bildir')),
                if (canReply)
                  PopupMenuItem(value: 'reply', child: Text(r.reply == null ? 'Yanıtla' : 'Yanıtı düzenle')),
              ],
            ),
          ],
        ),
        const SizedBox(height: Gap.sm),
        Stars(value: r.rating.toDouble(), size: 17),
        if ((r.comment ?? '').isNotEmpty) ...[
          const SizedBox(height: Gap.sm),
          Text(r.comment!, style: context.text.bodyMedium),
        ],
        if (r.images.isNotEmpty) ...[
          const SizedBox(height: Gap.md),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final (i, image) in r.images.indexed)
                PhotoThumb(
                  bucket: ImageBucket.reviewImages,
                  path: image.storagePath,
                  isPending: image.isPending,
                  onTap: () => showGallery(
                    context,
                    bucket: ImageBucket.reviewImages,
                    paths: [for (final i in r.images) i.storagePath],
                    initial: i,
                  ),
                ),
            ],
          ),
        ],
        if (r.reply != null)
          Container(
            margin: const EdgeInsets.only(top: Gap.md, right: Gap.md),
            padding: const EdgeInsets.all(Gap.md),
            decoration: BoxDecoration(
              color: context.colors.primaryLight,
              borderRadius: BorderRadius.circular(Radii.sm),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('İşletmenin yanıtı', style: context.text.labelLarge),
                const SizedBox(height: 4),
                Text(r.reply!.content, style: context.text.bodyMedium),
              ],
            ),
          )
        else if (canReply)
          TextButton.icon(
            onPressed: () => _reply(context, ref),
            icon: const Icon(Icons.reply_rounded, size: 18),
            label: const Text('Yanıtla'),
          ),
      ],
    );
  }
}

class _ReplyDialog extends StatefulWidget {
  const _ReplyDialog({required this.initial});
  final String initial;

  @override
  State<_ReplyDialog> createState() => _ReplyDialogState();
}

class _ReplyDialogState extends State<_ReplyDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Yanıtın'),
    content: TextField(controller: _text, maxLines: 5, minLines: 3, maxLength: 1000, autofocus: true),
    actions: [
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('Vazgeç')),
      ListenableBuilder(
        listenable: _text,
        builder: (context, _) => TextButton(
          onPressed: _text.text.trim().length < 2 ? null : () => Navigator.pop(context, _text.text),
          child: const Text('Yayınla'),
        ),
      ),
    ],
  );
}

class PhotoThumb extends StatelessWidget {
  const PhotoThumb({
    super.key,
    required this.bucket,
    required this.path,
    this.onTap,
    this.isPending = false,
    this.size = 88,
  });
  final ImageBucket bucket;
  final String path;
  final VoidCallback? onTap;
  final bool isPending;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(Radii.sm),
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RemoteImage(
            bucket: bucket,
            path: path,
            cacheWidth: 300,
            fallback: ColoredBox(
              color: context.scheme.surfaceContainerHighest,
              child: Icon(Icons.image_outlined, color: context.colors.textSecondary),
            ),
          ),
          if (isPending)
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: double.infinity,
                color: Colors.black.withValues(alpha: 0.6),
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Text(
                  'İnceleniyor',
                  textAlign: TextAlign.center,
                  style: context.text.labelSmall?.copyWith(color: Colors.white),
                ),
              ),
            ),
          if (onTap != null)
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onTap,
                child: Semantics(button: true, label: 'Fotoğrafı büyüt'),
              ),
            ),
        ],
      ),
    ),
  );
}

Future<void> showGallery(
  BuildContext context, {
  required ImageBucket bucket,
  required List<String> paths,
  int initial = 0,
}) => Navigator.of(context, rootNavigator: true).push(
  MaterialPageRoute<void>(
    fullscreenDialog: true,
    builder: (_) => Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(backgroundColor: Colors.black, foregroundColor: Colors.white),
      body: PageView.builder(
        controller: PageController(initialPage: initial),
        itemCount: paths.length,
        itemBuilder: (_, i) => InteractiveViewer(
          maxScale: 4,
          child: RemoteImage(
            bucket: bucket,
            path: paths[i],
            fit: BoxFit.contain,
            fallback: const Center(child: Icon(Icons.image_outlined, color: Colors.white54, size: 48)),
          ),
        ),
      ),
    ),
  ),
);
