import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/errors/failure.dart';
import '../../../core/services/image_service.dart';
import '../../../shared/widgets/feedback.dart';
import '../../../shared/widgets/rating.dart';
import '../../auth/presentation/login_page.dart';
import '../domain/review.dart';
import 'reviews_controller.dart';

/// Kullanıcının bu işletmede yorumu varsa düzenleme olarak açar.
Future<void> openReviewForm(BuildContext context, WidgetRef ref, String businessId) async {
  if (!await ensureSignedIn(context, ref) || !context.mounted) return;
  try {
    final mine = await ref.read(reviewRepositoryProvider).mine();
    if (!context.mounted) return;
    final existing = mine.where((r) => r.businessId == businessId).firstOrNull;
    if (existing != null && !existing.isPublished) {
      showMessage(context, 'Bu işletmeye yazdığın yorum yayından kaldırıldığı için yeniden yazamazsın.');
      return;
    }
    await context.push('/business/$businessId/review', extra: existing);
  } catch (e) {
    if (context.mounted) showFailure(context, e);
  }
}

class ReviewFormPage extends ConsumerStatefulWidget {
  const ReviewFormPage({super.key, required this.businessId, this.existing});
  final String businessId;
  final MyReview? existing;

  @override
  ConsumerState<ReviewFormPage> createState() => _ReviewFormPageState();
}

class _ReviewFormPageState extends ConsumerState<ReviewFormPage> {
  late int _rating = widget.existing?.rating ?? 0;
  late final _comment = TextEditingController(text: widget.existing?.comment);
  final _photos = <ProcessedImage>[];

  /// Yorum kaydedildi ama fotoğraf yüklenemediyse ikinci denemede aynı yorum güncellenir.
  late String? _reviewId = widget.existing?.id;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    try {
      final image = await ref.read(imageServiceProvider).pick(ImagePreset.gallery);
      if (image != null && mounted) setState(() => _photos.add(image));
    } catch (e) {
      if (mounted) showFailure(context, e);
    }
  }

  Future<void> _submit() async {
    if (_rating == 0) throw const ValidationFailure('Önce yıldız seçerek puan ver.');
    final repo = ref.read(reviewRepositoryProvider);
    _reviewId = await repo.save(
      businessId: widget.businessId,
      reviewId: _reviewId,
      rating: _rating,
      comment: _comment.text,
    );
    final hadPhotos = _photos.isNotEmpty;
    try {
      while (_photos.isNotEmpty) {
        await repo.addImage(_reviewId!, _photos.first);
        if (mounted) setState(() => _photos.removeAt(0));
      }
    } on Failure catch (e) {
      refreshReviews(ref, widget.businessId);
      throw ValidationFailure('Yorumun kaydedildi ancak fotoğraf eklenemedi: ${e.message}');
    }
    refreshReviews(ref, widget.businessId);
    if (!mounted) return;
    showMessage(
      context,
      hadPhotos ? 'Yorumun yayınlandı. Fotoğraflar incelendikten sonra görünecek.' : 'Yorumun yayınlandı.',
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.existing == null ? 'Yorum yaz' : 'Yorumu düzenle')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(Gap.page),
        children: [
          Text('Deneyimin nasıldı?', textAlign: TextAlign.center, style: context.text.headlineSmall),
          const SizedBox(height: Gap.sm),
          StarPicker(value: _rating, onChanged: (v) => setState(() => _rating = v)),
          SizedBox(
            height: 28,
            child: Center(
              child: Text(
                const ['Puan vermek için yıldızlara dokun', 'Çok kötü', 'Kötü', 'Orta', 'İyi', 'Çok iyi'][_rating],
                style: context.text.bodySmall,
              ),
            ),
          ),
          const SizedBox(height: Gap.lg),
          TextField(
            key: const Key('review_comment'),
            controller: _comment,
            minLines: 5,
            maxLines: 10,
            maxLength: 1000,
            decoration: const InputDecoration(
              labelText: 'Yorumun (isteğe bağlı)',
              hintText: 'Hizmet, ilgi ve fiyat hakkında ne düşünüyorsun?',
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: Gap.sm),
          Text('Fotoğraflar', style: context.text.titleSmall),
          Text('En fazla ${ReviewRepository.maxImages} fotoğraf ekleyebilirsin.', style: context.text.bodySmall),
          const SizedBox(height: Gap.sm),
          Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final (i, p) in _photos.indexed)
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(Radii.sm),
                      child: Image.memory(p.thumbnail, width: 88, height: 88, fit: BoxFit.cover),
                    ),
                    Positioned(
                      top: -4,
                      right: -4,
                      child: IconButton(
                        tooltip: 'Fotoğrafı kaldır',
                        onPressed: () => setState(() => _photos.removeAt(i)),
                        icon: const CircleAvatar(
                          radius: 11,
                          backgroundColor: Colors.black87,
                          child: Icon(Icons.close_rounded, size: 14, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              if (_photos.length < ReviewRepository.maxImages)
                Material(
                  color: context.scheme.surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Radii.sm),
                    side: BorderSide(color: context.scheme.outline),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: _addPhoto,
                    child: SizedBox.square(
                      dimension: 88,
                      child: Icon(
                        Icons.add_a_photo_outlined,
                        color: context.scheme.primary,
                        semanticLabel: 'Fotoğraf ekle',
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: Gap.xl),
          AsyncButton(key: const Key('review_submit'), label: 'Yorumu yayınla', onPressed: _submit),
          const SizedBox(height: Gap.md),
          Text(
            'Yorumunda adın görünür. Kişisel bilgi veya hakaret içeren yorumlar kaldırılabilir.',
            textAlign: TextAlign.center,
            style: context.text.bodySmall,
          ),
        ],
      ),
    ),
  );
}
