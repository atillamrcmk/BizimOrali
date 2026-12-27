import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/errors/failure.dart';
import '../../../core/services/external_launcher.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/geo.dart';
import '../../../shared/design_system/category_style.dart';
import '../../../shared/widgets/feedback.dart';
import '../../../shared/widgets/rating.dart';
import '../../business/domain/business.dart';
import '../../business/presentation/widgets/business_card.dart';
import '../../reference/reference_providers.dart';
import '../../search/domain/search_filters.dart';
import '../../settings/preferences.dart';
import '../domain/map_service.dart';
import 'business_map.dart';
import 'map_controller.dart';
import 'map_providers.dart';

class MapPage extends ConsumerStatefulWidget {
  const MapPage({super.key});

  @override
  ConsumerState<MapPage> createState() => _MapPageState();
}

class _MapPageState extends ConsumerState<MapPage> {
  MapCommands? _map;

  Future<void> _locate() async {
    try {
      final point = await ref.read(currentLocationProvider.notifier).request();
      await _map?.moveTo(point, zoom: 13);
    } catch (e) {
      if (mounted) showFailure(context, e);
    }
  }

  Future<void> _pickRadius(double? current) async {
    if (ref.read(currentLocationProvider) == null) await _locate();
    if (!mounted || ref.read(currentLocationProvider) == null) return;
    final picked = await showModalBottomSheet<double>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in [0.0, ...SearchFilters.radiusOptions])
              ListTile(
                title: Text(r == 0 ? 'Mesafe sınırı yok' : '${r ~/ 1000} km içinde'),
                trailing: (current ?? 0) == r ? Icon(Icons.check_rounded, color: context.scheme.primary) : null,
                onTap: () => Navigator.pop(context, r),
              ),
          ],
        ),
      ),
    );
    if (picked != null) ref.read(mapControllerProvider.notifier).setRadius(picked == 0 ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(mapServiceProvider);
    if (!service.isAvailable) {
      return Scaffold(
        appBar: AppBar(title: const Text('Harita')),
        body: StateMessage(
          icon: Icons.map_outlined,
          title: 'Harita kullanılamıyor',
          message: 'İşletmeleri listede arayabilir, yol tarifini açabilirsin.',
          actionLabel: 'Listeye git',
          onAction: () => context.push('/search'),
        ),
      );
    }
    final state = ref.watch(mapControllerProvider);
    final controller = ref.read(mapControllerProvider.notifier);
    final prefs = ref.watch(preferencesProvider);
    final cities = ref.watch(citiesProvider);
    final location = ref.watch(currentLocationProvider);
    if (cities.isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    final city = cities.value?.where((c) => c.id == prefs.residence?.cityId).firstOrNull;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: service.build(
              MapViewOptions(
                center: location ?? (city == null ? defaultCenter : GeoPoint(city.latitude, city.longitude)),
                zoom: location != null ? 11.5 : 9.5,
                markers: markersOf(state.businesses),
                selectedId: state.selected?.id,
                userLocation: location,
                onReady: (m) => _map = m,
                onIdle: (bounds, _) => controller.onIdle(bounds),
                onTap: (_) => controller.select(null),
                onMarkerTap: (id) => controller.select(state.businesses.where((b) => b.id == id).firstOrNull),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                _filters(context, state, controller, prefs),
                if (state.isLoading)
                  const _MapPill(
                    child: SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                  )
                else if (state.error != null)
                  _MapPill(onTap: controller.search, child: Text('${failureMessage(state.error!)} Tekrar dene'))
                else if (state.canSearchHere)
                  _MapPill(
                    key: const Key('search_here'),
                    onTap: controller.search,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.refresh_rounded, size: 18, color: context.scheme.primary),
                        const SizedBox(width: 6),
                        const Text('Bu bölgede ara'),
                      ],
                    ),
                  )
                else if (state.businesses.isEmpty)
                  const _MapPill(child: Text('Bu alanda işletme yok')),
              ],
            ),
          ),
          Positioned(
            left: Gap.lg,
            right: Gap.lg,
            bottom: Gap.lg,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _RoundButton(icon: Icons.add_rounded, tooltip: 'Yakınlaştır', onTap: () => _map?.zoomBy(1)),
                const SizedBox(height: Gap.sm),
                _RoundButton(icon: Icons.remove_rounded, tooltip: 'Uzaklaştır', onTap: () => _map?.zoomBy(-1)),
                const SizedBox(height: Gap.sm),
                _RoundButton(icon: Icons.my_location_rounded, tooltip: 'Konumuma dön', onTap: _locate),
                if (state.selected != null) ...[
                  const SizedBox(height: Gap.md),
                  _SelectedCard(business: state.selected!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filters(BuildContext context, MapState state, MapController controller, Preferences prefs) {
    final categories = ref.watch(mainCategoriesProvider).value ?? const [];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: Gap.sm),
      child: Row(
        spacing: Gap.sm,
        children: [
          if (prefs.hometown != null)
            FilterChip(
              label: Text(hometownAdjective(prefs.hometown!.cityName)),
              selected: state.onlyHometown,
              onSelected: (_) => controller.toggleHometown(),
            ),
          ActionChip(
            avatar: const Icon(Icons.radar_rounded, size: 18),
            label: Text(state.radiusMeters == null ? 'Mesafe' : '${state.radiusMeters! ~/ 1000} km'),
            onPressed: () => _pickRadius(state.radiusMeters),
          ),
          for (final c in categories)
            FilterChip(
              avatar: Icon(
                categoryIcon(c.iconKey),
                size: 18,
                color: state.category?.id == c.id ? context.scheme.onPrimary : context.scheme.primary,
              ),
              label: Text(c.name),
              selected: state.category?.id == c.id,
              onSelected: (on) => controller.setCategory(on ? c : null),
            ),
        ],
      ),
    );
  }
}

class _MapPill extends StatelessWidget {
  const _MapPill({super.key, required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Gap.page),
    child: Material(
      color: context.scheme.surface,
      elevation: 2,
      shadowColor: Colors.black38,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 10),
            child: DefaultTextStyle.merge(
              style: context.text.titleSmall,
              child: Center(widthFactor: 1, heightFactor: 1, child: child),
            ),
          ),
        ),
      ),
    ),
  );
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    tooltip: tooltip,
    style: IconButton.styleFrom(
      backgroundColor: context.scheme.surface,
      minimumSize: const Size.square(48),
      elevation: 2,
      shadowColor: Colors.black38,
    ),
    icon: Icon(icon, color: context.scheme.primary),
  );
}

class _SelectedCard extends ConsumerWidget {
  const _SelectedCard({required this.business});
  final BusinessSummary business;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final b = business;
    return Material(
      key: const Key('map_selected_card'),
      color: context.scheme.surface,
      elevation: 4,
      shadowColor: Colors.black38,
      borderRadius: BorderRadius.circular(Radii.lg),
      child: Padding(
        padding: const EdgeInsets.all(Gap.md),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(Radii.sm),
                  child: SizedBox.square(dimension: 78, child: BusinessCover(business: b, cacheWidth: 260)),
                ),
                const SizedBox(width: Gap.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 4,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              b.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: context.text.titleMedium,
                            ),
                          ),
                          if (b.isVerified) ...[const SizedBox(width: 4), const VerifiedBadge(size: 16)],
                        ],
                      ),
                      RatingLabel(average: b.averageRating, count: b.reviewCount),
                      Wrap(
                        spacing: Gap.sm,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (b.hometownCity != null) HometownLabel(city: b.hometownCity!),
                          if (b.distanceMeters != null)
                            Text(formatDistance(b.distanceMeters!), style: context.text.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
                FavoriteButton(business: b, filled: false),
              ],
            ),
            const SizedBox(height: Gap.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () async {
                      ref.read(businessRepositoryProvider).track(b.id, BusinessEvent.directionsTap);
                      try {
                        await ref
                            .read(externalLauncherProvider)
                            .open(ExternalLauncher.directionsUri(b.latitude, b.longitude));
                      } catch (e) {
                        if (context.mounted) showFailure(context, e);
                      }
                    },
                    child: const Text('Yol tarifi'),
                  ),
                ),
                const SizedBox(width: Gap.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: () => context.push('/business/${b.id}', extra: b),
                    child: const Text('İşletmeyi gör', textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
