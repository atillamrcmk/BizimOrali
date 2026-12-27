import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../../../../app/providers.dart';
import '../../../../app/theme/tokens.dart';
import '../../../../core/services/external_launcher.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/rating.dart';
import '../../../../shared/widgets/remote_image.dart';
import '../../../map/presentation/business_map.dart';
import '../../../reports/domain/report.dart';
import '../../../reports/presentation/report_sheet.dart';
import '../../../reviews/domain/review.dart';
import '../../../reviews/presentation/review_form_page.dart';
import '../../../reviews/presentation/review_widgets.dart';
import '../../../reviews/presentation/reviews_controller.dart';
import '../../domain/business.dart';
import '../../domain/opening_hours.dart';
import '../business_providers.dart';
import '../widgets/business_card.dart';

class BusinessDetailPage extends ConsumerStatefulWidget {
  const BusinessDetailPage({super.key, required this.id, this.preview});
  final String id;

  /// Listeden gelen kart; ayrıntı yüklenirken başlık hemen görünür.
  final BusinessSummary? preview;

  @override
  ConsumerState<BusinessDetailPage> createState() => _BusinessDetailPageState();
}

class _BusinessDetailPageState extends ConsumerState<BusinessDetailPage> {
  @override
  void initState() {
    super.initState();
    ref.read(businessRepositoryProvider).track(widget.id, BusinessEvent.profileView);
  }

  Future<void> _open(Uri uri, [BusinessEvent? event]) async {
    if (event != null) ref.read(businessRepositoryProvider).track(widget.id, event);
    try {
      await ref.read(externalLauncherProvider).open(uri);
    } catch (e) {
      if (mounted) showFailure(context, e);
    }
  }

  void _directions(BusinessSummary b) =>
      _open(ExternalLauncher.directionsUri(b.latitude, b.longitude), BusinessEvent.directionsTap);

  Future<void> _share(BusinessSummary b) => SharePlus.instance.share(
    ShareParams(
      text:
          '${b.name} · ${b.categoryName}, ${b.district}/${b.city}\n${ExternalLauncher.directionsUri(b.latitude, b.longitude)}',
    ),
  );

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(businessDetailProvider(widget.id));
    final d = detail.value;
    final b = d?.summary ?? widget.preview;
    if (b == null || (detail.hasError && !detail.isLoading && d == null)) {
      return Scaffold(
        appBar: AppBar(),
        body: detail.hasError && !detail.isLoading
            ? StateMessage.failure(detail.error!, onRetry: () => ref.invalidate(businessDetailProvider(widget.id)))
            : const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(businessDetailProvider(widget.id).future),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              expandedHeight: 220,
              pinned: true,
              leading: Center(
                child: IconButton(
                  onPressed: () => context.canPop() ? context.pop() : context.go('/home'),
                  tooltip: 'Geri',
                  style: IconButton.styleFrom(backgroundColor: context.scheme.surface.withValues(alpha: 0.94)),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
              ),
              actions: [
                IconButton(
                  onPressed: () => _share(b),
                  tooltip: 'Paylaş',
                  style: IconButton.styleFrom(backgroundColor: context.scheme.surface.withValues(alpha: 0.94)),
                  icon: const Icon(Icons.share_outlined, size: 22),
                ),
                FavoriteButton(business: b),
                const SizedBox(width: Gap.sm),
              ],
              flexibleSpace: FlexibleSpaceBar(background: BusinessCover(business: b, iconSize: 72, cacheWidth: 1200)),
            ),
            SliverList.list(
              children: [
                _header(context, b, d),
                if (d == null)
                  const Padding(
                    padding: EdgeInsets.all(Gap.xxl),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  ..._sections(context, d),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _header(BuildContext context, BusinessSummary b, BusinessDetail? d) => Padding(
    padding: const EdgeInsets.fromLTRB(Gap.page, Gap.lg, Gap.page, Gap.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (d?.cachedAt != null)
          _Notice(
            icon: Icons.wifi_off_rounded,
            text: 'İnternet yok. ${formatRelativeDate(d!.cachedAt!)} kaydedilen bilgileri görüyorsun.',
          ),
        if (b.isSynthetic)
          const _Notice(
            icon: Icons.science_outlined,
            text: 'Bu bir test kaydıdır. Gerçek bir işletmeye ait değildir; arama ve WhatsApp kapalıdır.',
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(child: Text(b.name, style: context.text.headlineMedium)),
            if (b.isVerified) ...[
              const SizedBox(width: Gap.sm),
              const Padding(padding: EdgeInsets.only(top: 4), child: VerifiedBadge(size: 22)),
            ],
          ],
        ),
        const SizedBox(height: Gap.xs),
        Text(
          [b.categoryName, '${b.district}, ${b.city}'].join(' · '),
          style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary),
        ),
        const SizedBox(height: Gap.sm),
        Wrap(
          spacing: Gap.md,
          runSpacing: Gap.sm,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            InkWell(
              onTap: () => context.push('/business/${b.id}/reviews'),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: RatingLabel(average: b.averageRating, count: b.reviewCount, showWord: true),
              ),
            ),
            if (b.hometownCity != null) HometownLabel(city: b.hometownCity!),
            OpenLabel(isOpen: b.isOpen),
            if (b.distanceMeters != null)
              Text('${formatDistance(b.distanceMeters!)} uzakta', style: context.text.bodySmall),
          ],
        ),
        const SizedBox(height: Gap.lg),
        Row(
          children: [
            _Action(
              icon: Icons.call_rounded,
              label: 'Ara',
              onTap: d?.phone == null || b.isSynthetic
                  ? null
                  : () => _open(ExternalLauncher.callUri(d!.phone!), BusinessEvent.phoneTap),
            ),
            _Action(
              icon: Icons.chat_rounded,
              label: 'WhatsApp',
              onTap: d?.whatsapp == null || b.isSynthetic
                  ? null
                  : () => _open(ExternalLauncher.whatsappUri(d!.whatsapp!), BusinessEvent.whatsappTap),
            ),
            _Action(
              key: const Key('directions'),
              icon: Icons.directions_rounded,
              label: 'Yol tarifi',
              onTap: () => _directions(b),
            ),
            _Action(icon: Icons.share_rounded, label: 'Paylaş', onTap: () => _share(b)),
          ],
        ),
      ],
    ),
  );

  List<Widget> _sections(BuildContext context, BusinessDetail d) {
    final b = d.summary;
    final today = istanbulNow().weekday;
    final ReviewsKey key = (businessId: b.id, sort: ReviewSort.newest, withPhotos: false);
    final reviews = ref.watch(reviewsProvider(key));
    final contacts = [
      if (d.phone != null && !b.isSynthetic)
        (Icons.call_outlined, d.phone!, () => _open(ExternalLauncher.callUri(d.phone!), BusinessEvent.phoneTap)),
      if (d.website != null) (Icons.language_rounded, d.website!, () => _open(Uri.parse(d.website!))),
      if (d.instagram != null)
        (Icons.alternate_email_rounded, d.instagram!, () => _open(ExternalLauncher.instagramUri(d.instagram!))),
    ];
    return [
      for (final c in d.campaigns)
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, 0),
          child: Container(
            padding: const EdgeInsets.all(Gap.lg),
            decoration: BoxDecoration(
              color: context.colors.warningSurface,
              borderRadius: BorderRadius.circular(Radii.md),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.local_offer_rounded, color: context.colors.warning),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(c.title, style: context.text.titleSmall),
                      if (c.description != null) Text(c.description!, style: context.text.bodyMedium),
                      const SizedBox(height: 2),
                      Text('Son gün: ${formatDate(c.endsAt)}', style: context.text.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      if ((d.description ?? '').isNotEmpty)
        _Section(
          title: 'Hakkında',
          child: Text(d.description!, style: context.text.bodyMedium),
        ),
      if (d.services.isNotEmpty)
        _Section(
          title: 'Hizmetler',
          child: Column(
            children: [
              for (final s in d.services)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name, style: context.text.bodyLarge),
                            if (s.description != null) Text(s.description!, style: context.text.bodySmall),
                          ],
                        ),
                      ),
                      if (s.priceFrom != null) ...[
                        const SizedBox(width: Gap.md),
                        Text(formatPriceRange(s.priceFrom, s.priceTo)!, style: context.text.titleSmall),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      if (d.images.isNotEmpty)
        _Section(
          title: 'Fotoğraflar',
          child: Wrap(
            spacing: Gap.sm,
            runSpacing: Gap.sm,
            children: [
              for (final (i, image) in d.images.indexed)
                PhotoThumb(
                  bucket: ImageBucket.businessImages,
                  path: image.thumbnailPath,
                  size: 104,
                  onTap: () => showGallery(
                    context,
                    bucket: ImageBucket.businessImages,
                    paths: [for (final i in d.images) i.storagePath],
                    initial: i,
                  ),
                ),
            ],
          ),
        ),
      _Section(
        title: 'Yorumlar',
        trailing: b.reviewCount == 0
            ? null
            : TextButton(
                key: const Key('all_reviews'),
                onPressed: () => context.push('/business/${b.id}/reviews'),
                child: const Text('Tümünü gör'),
              ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (b.reviewCount > 0) RatingOverview(summary: d.ratingSummary),
            for (final r in (reviews.value?.items ?? const <Review>[]).take(2)) ...[
              const SizedBox(height: Gap.lg),
              ReviewTile(review: r, businessId: b.id, businessName: b.name, canReply: d.isMember),
            ],
            if (reviews.hasError && !reviews.isLoading)
              StateMessage.failure(reviews.error!, compact: true, onRetry: () => ref.invalidate(reviewsProvider(key))),
            if (!d.isMember) ...[
              const SizedBox(height: Gap.lg),
              OutlinedButton.icon(
                key: const Key('write_review'),
                onPressed: () => openReviewForm(context, ref, b.id),
                icon: const Icon(Icons.edit_rounded, size: 20),
                label: const Text('Yorum yaz'),
              ),
            ],
          ],
        ),
      ),
      _Section(
        title: 'Çalışma saatleri',
        child: d.workingHours.isEmpty
            ? Text('İşletme çalışma saatlerini belirtmemiş.', style: context.text.bodyMedium)
            : Column(
                children: [
                  for (final h in d.workingHours)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            dayNames[h.dayOfWeek - 1],
                            style: h.dayOfWeek == today ? context.text.titleSmall : context.text.bodyMedium,
                          ),
                          Text(
                            describeDay(h),
                            style: h.dayOfWeek == today ? context.text.titleSmall : context.text.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
      ),
      _Section(
        title: 'Adres',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              [d.address, b.neighborhood, '${b.district}/${b.city}'].nonNulls.join(', '),
              style: context.text.bodyMedium,
            ),
            const SizedBox(height: Gap.md),
            ClipRRect(
              borderRadius: BorderRadius.circular(Radii.md),
              child: SizedBox(height: 180, child: BusinessMap(businesses: [b])),
            ),
            const SizedBox(height: Gap.md),
            OutlinedButton.icon(
              onPressed: () => _directions(b),
              icon: const Icon(Icons.directions_rounded, size: 20),
              label: const Text('Yol tarifi al'),
            ),
          ],
        ),
      ),
      if (contacts.isNotEmpty)
        _Section(
          title: 'İletişim',
          child: Column(
            children: [
              for (final (icon, label, action) in contacts)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(icon),
                  title: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                  onTap: action,
                ),
            ],
          ),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(Gap.md, Gap.lg, Gap.md, Gap.xxl),
        child: Wrap(
          alignment: WrapAlignment.center,
          children: [
            TextButton(
              onPressed: () => showReportSheet(
                context,
                ref,
                target: ReportTarget.business(b.id),
                title: 'Yanlış bilgi bildir',
                reasons: const [ReportReason.wrongContact, ReportReason.wrongLocation, ReportReason.other],
              ),
              child: const Text('Yanlış bilgi bildir'),
            ),
            TextButton(
              onPressed: () => showReportSheet(
                context,
                ref,
                target: ReportTarget.business(b.id),
                title: 'İşletmeyi bildir',
                reasons: ReportReason.forBusiness,
              ),
              child: const Text('İşletmeyi bildir'),
            ),
          ],
        ),
      ),
    ];
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: Gap.md),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: context.colors.warning),
        const SizedBox(width: Gap.sm),
        Expanded(
          child: Text(text, style: context.text.bodySmall?.copyWith(color: context.colors.warning)),
        ),
      ],
    ),
  );
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xl, Gap.page, 0),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(title, style: context.text.titleLarge)),
            ?trailing,
          ],
        ),
        const SizedBox(height: Gap.sm),
        child,
      ],
    ),
  );
}

class _Action extends StatelessWidget {
  const _Action({super.key, required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Opacity(
      opacity: onTap == null ? 0.45 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(Radii.sm),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: context.colors.primaryLight, shape: BoxShape.circle),
                child: Icon(icon, color: context.scheme.onPrimaryContainer, size: 22),
              ),
              const SizedBox(height: 6),
              FittedBox(child: Text(label, style: context.text.labelMedium)),
            ],
          ),
        ),
      ),
    ),
  );
}
