import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/geo.dart';
import '../../../shared/widgets/feedback.dart';
import '../../../shared/widgets/place_picker.dart';
import '../../profile/presentation/profile_controller.dart';
import '../../reference/reference_providers.dart';
import '../../settings/preferences.dart';

/// Memleket ve yaşanılan yer. İkisi de isteğe bağlıdır. Ayarlardan da açılır.
class PlacesPage extends ConsumerStatefulWidget {
  const PlacesPage({super.key});

  @override
  ConsumerState<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends ConsumerState<PlacesPage> {
  late PlaceChoice? _hometown = ref.read(preferencesProvider).hometown;
  late PlaceChoice? _residence = ref.read(preferencesProvider).residence;

  /// Konumdan yalnızca il tahmini yapılır (en yakın il merkezi) ve kullanıcıya düzeltme bırakılır.
  Future<void> _useLocation() async {
    final point = await ref.read(currentLocationProvider.notifier).request();
    final cities = await ref.read(citiesProvider.future);
    final nearest = cities.reduce(
      (a, b) =>
          point.distanceTo(GeoPoint(a.latitude, a.longitude)) <= point.distanceTo(GeoPoint(b.latitude, b.longitude))
          ? a
          : b,
    );
    if (!mounted) return;
    setState(() => _residence = PlaceChoice(cityId: nearest.id, cityName: nearest.name));
    showMessage(context, 'İl olarak ${nearest.name} seçildi. Yanlışsa değiştirebilirsin.');
  }

  Future<void> _save() async {
    await ref.read(preferencesProvider.notifier).savePlaces(hometown: _hometown, residence: _residence);
    await ref.read(profileProvider.notifier).syncPlaces();
    if (!mounted) return;
    context.canPop() ? context.pop() : context.go('/home');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(automaticallyImplyLeading: context.canPop()),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.xl),
              children: [
                Text('Memleketin neresi?', style: context.text.headlineMedium),
                const SizedBox(height: Gap.xs),
                Text(
                  'Hemşehrilerinin işletmelerini öne çıkarmak için kullanılır. İstemezsen boş bırakabilirsin.',
                  style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary),
                ),
                const SizedBox(height: Gap.lg),
                PlaceField(keyPrefix: 'hometown', value: _hometown, onChanged: (v) => setState(() => _hometown = v)),
                const SizedBox(height: Gap.xxl),
                Text('Nerede yaşıyorsun?', style: context.text.headlineMedium),
                const SizedBox(height: Gap.xs),
                Text(
                  'Yaşadığın şehirdeki işletmeleri gösterelim.',
                  style: context.text.bodyMedium?.copyWith(color: context.colors.textSecondary),
                ),
                const SizedBox(height: Gap.lg),
                PlaceField(keyPrefix: 'residence', value: _residence, onChanged: (v) => setState(() => _residence = v)),
                const SizedBox(height: Gap.md),
                AsyncButton(
                  label: 'Mevcut konumumu kullan',
                  icon: Icons.my_location_rounded,
                  outlined: true,
                  onPressed: _useLocation,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.lg),
            child: SizedBox(
              key: const Key('places_save'),
              width: double.infinity,
              child: AsyncButton(
                label: _hometown == null && _residence == null ? 'Şimdilik geç' : 'Devam et',
                onPressed: _save,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
