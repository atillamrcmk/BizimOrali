import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/rating.dart';
import '../../../../shared/widgets/remote_image.dart';
import '../../../auth/presentation/login_page.dart';
import '../../../favorites/presentation/favorites_controller.dart';
import '../../domain/business.dart';

class BusinessCover extends StatelessWidget {
  const BusinessCover({super.key, required this.business, this.iconSize = 34, this.cacheWidth = 640});
  final BusinessSummary business;
  final double iconSize;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) => RemoteImage(
    bucket: ImageBucket.businessImages,
    path: business.coverImagePath,
    cacheWidth: cacheWidth,
    fallback: CategoryArt(icon: business.categoryIcon, color: business.categoryColor, iconSize: iconSize),
  );
}

class FavoriteButton extends ConsumerWidget {
  const FavoriteButton({super.key, required this.business, this.filled = true});
  final BusinessSummary business;
  final bool filled;

  Future<void> _toggle(BuildContext context, WidgetRef ref) async {
    if (!await ensureSignedIn(context, ref)) return;
    try {
      final added = await ref.read(favoritesProvider.notifier).toggle(business);
      if (context.mounted) showMessage(context, added ? 'Favorilerine eklendi.' : 'Favorilerinden çıkarıldı.');
    } catch (e) {
      if (context.mounted) showFailure(context, e);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = ref.watch(isFavoriteProvider(business.id));
    return IconButton(
      key: Key('favorite_${business.id}'),
      onPressed: () => _toggle(context, ref),
      tooltip: active ? 'Favorilerden çıkar' : 'Favorilere ekle',
      isSelected: active,
      style: filled ? IconButton.styleFrom(backgroundColor: context.scheme.surface.withValues(alpha: 0.94)) : null,
      icon: Icon(
        active ? Icons.favorite_rounded : Icons.favorite_outline_rounded,
        size: 22,
        color: active ? context.scheme.error : context.scheme.onSurface,
      ),
    );
  }
}

class VerifiedBadge extends StatelessWidget {
  const VerifiedBadge({super.key, this.size = 18});
  final double size;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: 'Doğrulanmış işletme',
    child: Icon(
      Icons.verified_rounded,
      size: size,
      color: context.scheme.primary,
      semanticLabel: 'Doğrulanmış işletme',
    ),
  );
}

class HometownLabel extends StatelessWidget {
  const HometownLabel({super.key, required this.city});
  final String city;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
    decoration: BoxDecoration(color: context.colors.primaryLight, borderRadius: BorderRadius.circular(8)),
    child: Text(
      hometownAdjective(city),
      style: context.text.labelMedium?.copyWith(color: context.scheme.onPrimaryContainer, fontWeight: FontWeight.w700),
    ),
  );
}

/// Açık / kapalı; saat belirtilmemişse hiçbir şey iddia etmez.
class OpenLabel extends StatelessWidget {
  const OpenLabel({super.key, required this.isOpen, this.showUnknown = false});
  final bool? isOpen;
  final bool showUnknown;

  @override
  Widget build(BuildContext context) {
    if (isOpen == null) {
      return showUnknown ? Text('Çalışma saati belirtilmemiş', style: context.text.bodySmall) : const SizedBox.shrink();
    }
    return Text(
      isOpen! ? 'Açık' : 'Kapalı',
      style: context.text.labelMedium?.copyWith(
        color: isOpen! ? context.colors.success : context.scheme.error,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

String _meta(BusinessSummary b) =>
    [if (b.distanceMeters != null) formatDistance(b.distanceMeters!), b.district].join(' · ');

/// Ana sayfadaki yatay şeritlerin kartı.
class BusinessCarouselCard extends StatelessWidget {
  const BusinessCarouselCard({super.key, required this.business});
  final BusinessSummary business;
  static const width = 228.0;

  /// Büyük yazı boyutunda metin alanı orantılı uzar, taşma olmaz.
  static double heightFor(BuildContext context) => 126 + MediaQuery.textScalerOf(context).scale(108) + 26;

  @override
  Widget build(BuildContext context) {
    final b = business;
    return SizedBox(
      width: width,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: Key('business_${b.id}'),
          onTap: () => context.push('/business/${b.id}', extra: b),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 126,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    BusinessCover(business: b, iconSize: 44),
                    Positioned(top: 6, right: 6, child: FavoriteButton(business: b)),
                    if (b.campaignTitle != null)
                      Positioned(left: 8, bottom: 8, right: 8, child: CampaignTag(title: b.campaignTitle!)),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(Gap.md, 10, Gap.md, Gap.sm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              b.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleSmall,
                            ),
                          ),
                          if (b.isVerified) ...[const SizedBox(width: 4), const VerifiedBadge(size: 16)],
                        ],
                      ),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              b.categoryName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall,
                            ),
                          ),
                          if (b.isOpen != null) ...[
                            Text('  ·  ', style: context.text.bodySmall),
                            OpenLabel(isOpen: b.isOpen),
                          ],
                        ],
                      ),
                      RatingLabel(average: b.averageRating, count: b.reviewCount),
                      Row(
                        children: [
                          if (b.hometownCity != null) ...[
                            HometownLabel(city: b.hometownCity!),
                            const SizedBox(width: Gap.sm),
                          ],
                          Flexible(
                            child: Text(
                              _meta(b),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CampaignTag extends StatelessWidget {
  const CampaignTag({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: context.scheme.secondary, borderRadius: BorderRadius.circular(8)),
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: context.text.labelMedium?.copyWith(color: context.scheme.onSecondary, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

/// Arama, favori ve son görüntülenen listelerinin satırı.
class BusinessListTile extends StatelessWidget {
  const BusinessListTile({super.key, required this.business, this.trailing, this.onTap});
  final BusinessSummary business;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final b = business;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: Key('business_${b.id}'),
        onTap: onTap ?? () => context.push('/business/${b.id}', extra: b),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(Radii.sm),
                child: SizedBox(width: 88, height: 96, child: BusinessCover(business: b, cacheWidth: 300)),
              ),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            b.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: context.text.titleSmall,
                          ),
                        ),
                        if (b.isVerified) ...[const SizedBox(width: 4), const VerifiedBadge(size: 16)],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${b.categoryName} · ${_meta(b)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.text.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: Gap.sm,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        RatingLabel(average: b.averageRating, count: b.reviewCount),
                        OpenLabel(isOpen: b.isOpen),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (b.hometownCity != null) HometownLabel(city: b.hometownCity!),
                        if (b.campaignTitle != null) CampaignTag(title: b.campaignTitle!),
                      ],
                    ),
                  ],
                ),
              ),
              trailing ?? FavoriteButton(business: b, filled: false),
            ],
          ),
        ),
      ),
    );
  }
}

class BusinessListSkeleton extends StatelessWidget {
  const BusinessListSkeleton({super.key});

  @override
  Widget build(BuildContext context) => ListView.separated(
    padding: const EdgeInsets.all(Gap.page),
    physics: const NeverScrollableScrollPhysics(),
    itemCount: 5,
    separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
    itemBuilder: (_, _) => const SkeletonBox(height: 116, radius: Radii.md),
  );
}
