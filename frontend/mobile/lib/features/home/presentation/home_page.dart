import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/errors/failure.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/design_system/category_style.dart';
import '../../../shared/design_system/hometown_art.dart';
import '../../../shared/widgets/brand.dart';
import '../../../shared/widgets/feedback.dart';
import '../../business/domain/business.dart';
import '../../business/presentation/widgets/business_card.dart';
import '../../profile/presentation/profile_controller.dart';
import '../../reference/domain/reference.dart';
import '../../reference/reference_providers.dart';
import '../../settings/preferences.dart';
import 'home_providers.dart';

const _shortcuts = [
  ('otomotiv', 'Oto Servis'),
  ('yeme-icme', 'Yemek'),
  ('elektrik', 'Elektrik'),
  ('su-tesisati', 'Tesisat'),
  ('berber-kuafor', 'Berber'),
  ('nakliyat', 'Nakliyat'),
  ('insaat-tadilat', 'İnşaat'),
];

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider);
    final hometown = prefs.hometown;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(homeSectionProvider);
            try {
              await ref.read(homeSectionProvider(HomeSection.featured).future);
            } catch (_) {
              // Hata ilgili bölümde gösterilir.
            }
          },
          child: ListView(
            key: const PageStorageKey('home'),
            padding: const EdgeInsets.only(bottom: Gap.xl),
            children: [
              const _Header(),
              const Padding(padding: EdgeInsets.fromLTRB(Gap.page, Gap.lg, Gap.page, 0), child: _HometownCard()),
              const Padding(padding: EdgeInsets.fromLTRB(Gap.page, Gap.lg, Gap.page, 0), child: _SearchBox()),
              const Padding(padding: EdgeInsets.fromLTRB(Gap.md, Gap.lg, Gap.md, 0), child: _CategoryGrid()),
              if (hometown != null)
                _Section(
                  section: HomeSection.hometown,
                  title: 'Yakındaki hemşehrilerin',
                  subtitle: '${hometownAdjective(hometown.cityName)} işletmeler',
                  emptyText: prefs.residence == null
                      ? 'Kayıtlı ${hometownAdjective(hometown.cityName)} işletme bulunamadı.'
                      : '${prefs.residence!.cityName} içinde kayıtlı ${hometownAdjective(hometown.cityName)} işletme yok.',
                ),
              const _Section(section: HomeSection.featured, title: 'Öne çıkan işletmeler'),
              const _Section(section: HomeSection.campaigns, title: 'Aktif kampanyalar'),
              const _Section(section: HomeSection.topRated, title: 'En çok tavsiye edilenler'),
              const _Section(section: HomeSection.newest, title: 'Yeni eklenenler'),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(profileProvider).value?.displayName;
    final residence = ref.watch(preferencesProvider.select((p) => p.residence));
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BrandLogo(size: 25),
          const SizedBox(height: Gap.lg),
          Text(name == null ? 'Merhaba!' : 'Merhaba $name!', style: context.text.headlineMedium),
          InkWell(
            onTap: () => context.push('/places'),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.location_on_rounded, size: 18, color: context.scheme.primary),
                  const SizedBox(width: 4),
                  Flexible(child: Text(residence?.label ?? 'Yaşadığın yeri seç', style: context.text.titleSmall)),
                  const Icon(Icons.expand_more_rounded, size: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HometownCard extends ConsumerWidget {
  const _HometownCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hometown = ref.watch(preferencesProvider.select((p) => p.hometown));
    const onCard = Colors.white;
    return Material(
      color: const Color(0xFF006B54),
      borderRadius: BorderRadius.circular(Radii.lg),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('hometown_card'),
        onTap: () => context.push('/places'),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 142),
          child: Stack(
            children: [
              Positioned(
                right: 0,
                top: 0,
                bottom: 0,
                width: 220,
                child: ShaderMask(
                  blendMode: BlendMode.dstIn,
                  shaderCallback: (r) => const LinearGradient(
                    colors: [Colors.transparent, Colors.black],
                    stops: [0, 0.35],
                  ).createShader(r),
                  child: HometownArt(cityId: hometown?.cityId),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Gap.page, Gap.lg, 150, Gap.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Memleketim', style: context.text.labelLarge?.copyWith(color: const Color(0xFFCBEBDF))),
                    const SizedBox(height: 2),
                    Text(
                      hometown?.cityName ?? 'Henüz seçilmedi',
                      style: context.text.headlineMedium?.copyWith(color: onCard),
                    ),
                    const SizedBox(height: Gap.md),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: Gap.md, vertical: 7),
                      decoration: BoxDecoration(color: onCard, borderRadius: BorderRadius.circular(10)),
                      child: Text(
                        hometown == null ? 'Seç' : 'Değiştir',
                        style: context.text.labelLarge?.copyWith(color: const Color(0xFF004D3D)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchBox extends ConsumerWidget {
  const _SearchBox();

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    button: true,
    child: Material(
      color: context.scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Radii.md),
        side: BorderSide(color: context.colors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const Key('home_search'),
        onTap: () => context.push(
          '/search',
          extra: homeFilters(HomeSection.featured, ref.read(preferencesProvider), hasLocation: false),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 15),
          child: Row(
            children: [
              Icon(Icons.search_rounded, color: context.scheme.primary),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Text(
                  'Ne arıyorsun?',
                  style: context.text.bodyLarge?.copyWith(color: context.colors.textSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _CategoryGrid extends ConsumerWidget {
  const _CategoryGrid();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    if (categories.hasError) {
      return StateMessage.failure(categories.error!, compact: true, onRetry: () => ref.invalidate(categoriesProvider));
    }
    final bySlug = {for (final c in categories.value ?? const <Category>[]) c.slug: c};
    return LayoutBuilder(
      builder: (context, box) {
        final width = box.maxWidth / 4;
        return Wrap(
          runSpacing: Gap.sm,
          children: [
            for (final (slug, label) in _shortcuts)
              SizedBox(
                width: width,
                child: _CategoryButton(
                  key: Key('category_$slug'),
                  label: label,
                  category: bySlug[slug],
                  onTap: bySlug[slug] == null ? null : () => _open(context, ref, bySlug[slug]!),
                ),
              ),
            SizedBox(
              width: width,
              child: _CategoryButton(label: 'Tümü', onTap: () => context.push('/categories')),
            ),
          ],
        );
      },
    );
  }

  /// Kategori, hemşehri filtresiyle açılır; kullanıcı filtreyi tek dokunuşla kaldırabilir.
  void _open(BuildContext context, WidgetRef ref, Category category) => context.push(
    '/search',
    extra: homeFilters(
      HomeSection.hometown,
      ref.read(preferencesProvider),
      hasLocation: ref.read(currentLocationProvider) != null,
    ).copyWith(category: category),
  );
}

class _CategoryButton extends StatelessWidget {
  const _CategoryButton({super.key, required this.label, this.category, required this.onTap});
  final String label;
  final Category? category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = categoryColors(context, category?.colorKey ?? 'green');
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Radii.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Column(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(Radii.md)),
              child: Icon(
                category == null ? Icons.grid_view_rounded : categoryIcon(category!.iconKey),
                color: colors.foreground,
                size: 26,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: context.text.labelMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends ConsumerWidget {
  const _Section({required this.section, required this.title, this.subtitle, this.emptyText});
  final HomeSection section;
  final String title;
  final String? subtitle;

  /// Null ise boş bölüm tamamen gizlenir.
  final String? emptyText;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(homeSectionProvider(section));
    // Çevrimdışıyken aynı uyarı beş kez tekrarlanmasın: hatayı yalnızca ilk bölüm gösterir.
    if (items.hasError && section != HomeSection.featured) return const SizedBox.shrink();
    if (items.value?.isEmpty ?? false) {
      if (emptyText == null) return const SizedBox.shrink();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xl, Gap.sm, Gap.sm),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: context.text.titleLarge),
                    if (subtitle != null) Text(subtitle!, style: context.text.bodySmall),
                  ],
                ),
              ),
              if (items.value?.isNotEmpty ?? false)
                TextButton(
                  onPressed: () => context.push(
                    '/search',
                    extra: homeFilters(
                      section,
                      ref.read(preferencesProvider),
                      hasLocation: ref.read(currentLocationProvider) != null,
                    ),
                  ),
                  child: const Text('Tümü'),
                ),
            ],
          ),
        ),
        items.when(
          skipLoadingOnReload: true,
          loading: () => const _Strip.loading(),
          error: (e, _) => e is NetworkFailure
              ? _Offline(onRetry: () => ref.invalidate(homeSectionProvider))
              : StateMessage.failure(e, compact: true, onRetry: () => ref.invalidate(homeSectionProvider)),
          data: (list) => list.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Gap.page),
                  child: Text(emptyText!, style: context.text.bodyMedium),
                )
              : _Strip(items: list),
        ),
      ],
    );
  }
}

class _Strip extends StatelessWidget {
  const _Strip({required List<BusinessSummary> this.items});
  const _Strip.loading() : items = null;
  final List<BusinessSummary>? items;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: BusinessCarouselCard.heightFor(context),
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Gap.page),
      itemCount: items?.length ?? 3,
      separatorBuilder: (_, _) => const SizedBox(width: Gap.md),
      itemBuilder: (context, i) => items == null
          ? const SkeletonBox(width: BusinessCarouselCard.width, height: double.infinity, radius: Radii.md)
          : BusinessCarouselCard(business: items![i]),
    ),
  );
}

class _Offline extends StatelessWidget {
  const _Offline({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      StateMessage.failure(const NetworkFailure(), compact: true, onRetry: onRetry),
      TextButton(onPressed: () => context.push('/search'), child: const Text('Son görüntülenenleri aç')),
    ],
  );
}
