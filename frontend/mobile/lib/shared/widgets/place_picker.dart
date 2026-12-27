import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../../core/utils/formatters.dart';
import '../../features/reference/reference_providers.dart';
import '../../features/settings/preferences.dart';
import 'feedback.dart';

class PickerItem {
  const PickerItem(this.id, this.name);
  final int id;
  final String name;
}

/// Aranabilir seçim listesi. Türkçe karakter duyarsızdır: "canakkale" → "Çanakkale".
Future<PickerItem?> showSearchPicker(
  BuildContext context, {
  required String title,
  required String searchHint,
  required AsyncValue<List<PickerItem>> Function(WidgetRef ref) watch,
}) => showModalBottomSheet<PickerItem>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _SearchPicker(title: title, searchHint: searchHint, watch: watch),
);

class _SearchPicker extends ConsumerStatefulWidget {
  const _SearchPicker({required this.title, required this.searchHint, required this.watch});
  final String title;
  final String searchHint;
  final AsyncValue<List<PickerItem>> Function(WidgetRef ref) watch;

  @override
  ConsumerState<_SearchPicker> createState() => _SearchPickerState();
}

class _SearchPickerState extends ConsumerState<_SearchPicker> {
  String _text = '';

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: FractionallySizedBox(
      heightFactor: 0.85,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.page, Gap.md),
            child: Text(widget.title, style: context.text.headlineSmall),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: Gap.page),
            child: TextField(
              key: const Key('picker_search'),
              onChanged: (v) => setState(() => _text = normalizeTr(v)),
              decoration: InputDecoration(hintText: widget.searchHint, prefixIcon: const Icon(Icons.search_rounded)),
            ),
          ),
          const SizedBox(height: Gap.sm),
          Expanded(
            child: widget
                .watch(ref)
                .when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (e, _) => StateMessage.failure(e),
                  data: (items) {
                    final matches = items.where((i) => normalizeTr(i.name).contains(_text)).toList()
                      ..sort((a, b) {
                        int rank(PickerItem i) => normalizeTr(i.name).startsWith(_text) ? 0 : 1;
                        return rank(a).compareTo(rank(b));
                      });
                    if (matches.isEmpty) {
                      return const StateMessage(icon: Icons.search_off_rounded, title: 'Eşleşen sonuç yok');
                    }
                    return ListView.builder(
                      itemCount: matches.length,
                      itemBuilder: (context, i) => ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page),
                        title: Text(matches[i].name),
                        onTap: () => Navigator.pop(context, matches[i]),
                      ),
                    );
                  },
                ),
          ),
        ],
      ),
    ),
  );
}

/// İl + ilçe seçim alanı. Profil, onboarding, filtre ve başvuru formunda ortaktır.
class PlaceField extends StatelessWidget {
  const PlaceField({
    super.key,
    required this.value,
    required this.onChanged,
    this.cityLabel = 'İl seç',
    this.districtLabel = 'İlçe seç (isteğe bağlı)',
    this.keyPrefix = 'place',
  });
  final PlaceChoice? value;
  final ValueChanged<PlaceChoice?> onChanged;
  final String cityLabel;
  final String districtLabel;
  final String keyPrefix;

  Future<void> _pickCity(BuildContext context) async {
    final city = await showSearchPicker(
      context,
      title: 'İl seç',
      searchHint: 'İl ara',
      watch: (ref) => ref.watch(citiesProvider).whenData((l) => [for (final c in l) PickerItem(c.id, c.name)]),
    );
    if (city != null && city.id != value?.cityId) onChanged(PlaceChoice(cityId: city.id, cityName: city.name));
  }

  Future<void> _pickDistrict(BuildContext context) async {
    final place = value!;
    final district = await showSearchPicker(
      context,
      title: '${place.cityName} ilçeleri',
      searchHint: 'İlçe ara',
      watch: (ref) =>
          ref.watch(districtsProvider(place.cityId)).whenData((l) => [for (final d in l) PickerItem(d.id, d.name)]),
    );
    if (district != null) {
      onChanged(
        PlaceChoice(
          cityId: place.cityId,
          cityName: place.cityName,
          districtId: district.id,
          districtName: district.name,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      SelectField(
        key: Key('${keyPrefix}_city'),
        icon: Icons.location_city_rounded,
        label: cityLabel,
        value: value?.cityName,
        onTap: () => _pickCity(context),
        onClear: value == null ? null : () => onChanged(null),
      ),
      if (value != null) ...[
        const SizedBox(height: Gap.sm),
        SelectField(
          key: Key('${keyPrefix}_district'),
          icon: Icons.map_outlined,
          label: districtLabel,
          value: value?.districtName,
          onTap: () => _pickDistrict(context),
          onClear: value?.districtId == null
              ? null
              : () => onChanged(PlaceChoice(cityId: value!.cityId, cityName: value!.cityName)),
        ),
      ],
    ],
  );
}

class SelectField extends StatelessWidget {
  const SelectField({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
  });
  final IconData icon;
  final String label;
  final String? value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Material(
    color: context.scheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(Radii.sm + 2),
      side: BorderSide(color: context.colors.border),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 54),
        child: Padding(
          padding: const EdgeInsets.only(left: Gap.lg, right: Gap.xs),
          child: Row(
            children: [
              Icon(icon, size: 20, color: context.scheme.primary),
              const SizedBox(width: Gap.md),
              Expanded(
                child: Text(
                  value ?? label,
                  style: value == null
                      ? context.text.bodyLarge?.copyWith(color: context.colors.textSecondary)
                      : context.text.titleSmall,
                ),
              ),
              if (onClear != null)
                IconButton(onPressed: onClear, tooltip: 'Temizle', icon: const Icon(Icons.close_rounded, size: 20))
              else
                const Padding(padding: EdgeInsets.all(Gap.md), child: Icon(Icons.expand_more_rounded)),
            ],
          ),
        ),
      ),
    ),
  );
}
