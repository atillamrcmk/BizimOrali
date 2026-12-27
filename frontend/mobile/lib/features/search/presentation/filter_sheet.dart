import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/feedback.dart';
import '../../../shared/widgets/place_picker.dart';
import '../../reference/reference_providers.dart';
import '../domain/search_filters.dart';

Future<SearchFilters?> showFilterSheet(BuildContext context, SearchFilters filters) =>
    showModalBottomSheet<SearchFilters>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _FilterSheet(filters),
    );

class _FilterSheet extends ConsumerStatefulWidget {
  const _FilterSheet(this.initial);
  final SearchFilters initial;

  @override
  ConsumerState<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends ConsumerState<_FilterSheet> {
  late SearchFilters _f = widget.initial;

  Future<void> _pickRadius(double? radius) async {
    if (radius != null && ref.read(currentLocationProvider) == null) {
      try {
        await ref.read(currentLocationProvider.notifier).request();
      } catch (e) {
        if (mounted) showFailure(context, e);
        return;
      }
    }
    if (mounted) setState(() => _f = _f.copyWith(radiusMeters: radius));
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(top: Gap.xl, bottom: Gap.sm),
    child: Text(text, style: context.text.titleMedium),
  );

  Widget _chip(String label, bool selected, VoidCallback onTap) =>
      ChoiceChip(label: Text(label), selected: selected, onSelected: (_) => onTap());

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final main = categories.where((c) => c.parentId == null);
    final parentId = _f.category?.parentId ?? _f.category?.id;
    final children = categories.where((c) => c.parentId == parentId && parentId != null);
    return FractionallySizedBox(
      heightFactor: 0.92,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.sm, 0),
            child: Row(
              children: [
                Expanded(child: Text('Filtreler', style: context.text.headlineSmall)),
                TextButton(
                  onPressed: () => setState(() => _f = SearchFilters(text: _f.text, sort: _f.sort)),
                  child: const Text('Temizle'),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: Gap.page),
              children: [
                _title('Memleket'),
                PlaceField(
                  keyPrefix: 'filter_hometown',
                  value: _f.hometown,
                  onChanged: (v) => setState(() => _f = _f.copyWith(hometown: v)),
                ),
                _title('Bulunduğu yer'),
                PlaceField(
                  keyPrefix: 'filter_place',
                  value: _f.place,
                  onChanged: (v) => setState(() => _f = _f.copyWith(place: v)),
                ),
                _title('Mesafe'),
                Wrap(
                  spacing: Gap.sm,
                  runSpacing: Gap.sm,
                  children: [
                    _chip('Tümü', _f.radiusMeters == null, () => _pickRadius(null)),
                    for (final r in SearchFilters.radiusOptions)
                      _chip('${r ~/ 1000} km', _f.radiusMeters == r, () => _pickRadius(r)),
                  ],
                ),
                _title('En düşük puan'),
                Wrap(
                  spacing: Gap.sm,
                  runSpacing: Gap.sm,
                  children: [
                    _chip(
                      'Tümü',
                      _f.minimumRating == null,
                      () => setState(() => _f = _f.copyWith(minimumRating: null)),
                    ),
                    for (final r in const [3.0, 4.0, 4.5])
                      _chip(
                        '${formatRating(r)} ve üzeri',
                        _f.minimumRating == r,
                        () => setState(() => _f = _f.copyWith(minimumRating: r)),
                      ),
                  ],
                ),
                _title('Kategori'),
                Wrap(
                  spacing: Gap.sm,
                  runSpacing: Gap.sm,
                  children: [
                    _chip('Tümü', _f.category == null, () => setState(() => _f = _f.copyWith(category: null))),
                    for (final c in main)
                      _chip(c.name, parentId == c.id, () => setState(() => _f = _f.copyWith(category: c))),
                  ],
                ),
                if (children.isNotEmpty) ...[
                  _title('Alt kategori'),
                  Wrap(
                    spacing: Gap.sm,
                    runSpacing: Gap.sm,
                    children: [
                      for (final c in children)
                        _chip(
                          c.name,
                          _f.category?.id == c.id,
                          () => setState(
                            () => _f = _f.copyWith(
                              category: _f.category?.id == c.id ? main.firstWhere((m) => m.id == parentId) : c,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: Gap.lg),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Şu anda açık'),
                  value: _f.openNow,
                  onChanged: (v) => setState(() => _f = _f.copyWith(openNow: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Doğrulanmış işletme'),
                  value: _f.verifiedOnly,
                  onChanged: (v) => setState(() => _f = _f.copyWith(verifiedOnly: v)),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Kampanyalı işletme'),
                  value: _f.hasCampaign,
                  onChanged: (v) => setState(() => _f = _f.copyWith(hasCampaign: v)),
                ),
                const SizedBox(height: Gap.lg),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.md),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('filter_apply'),
                  onPressed: () => Navigator.pop(context, _f),
                  child: const Text('Sonuçları göster'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
