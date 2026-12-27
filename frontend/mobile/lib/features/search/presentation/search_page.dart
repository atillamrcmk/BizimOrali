import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/theme/tokens.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/design_system/category_style.dart';
import '../../../shared/widgets/feedback.dart';
import '../../business/domain/business.dart';
import '../../business/presentation/widgets/business_card.dart';
import '../../map/presentation/business_map.dart';
import '../../reference/domain/reference.dart';
import '../../reference/reference_providers.dart';
import '../domain/search_filters.dart';
import 'filter_sheet.dart';
import 'search_controller.dart';

class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key, required this.initial});
  final SearchFilters initial;

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  late final _text = TextEditingController(text: widget.initial.text);
  final _scroll = ScrollController();
  final _focus = FocusNode();
  bool _showMap = false;
  BusinessSummary? _selected;

  /// Kategori veya filtreyle gelindiyse doğrudan sonuç, boş geldiyse öneriler gösterilir.
  late bool _suggesting =
      widget.initial.category == null &&
      widget.initial.hometown == null &&
      !widget.initial.hasCampaign &&
      widget.initial.sort == BusinessSort.recommended;

  BusinessSearchController get _controller => ref.read(searchControllerProvider(widget.initial).notifier);

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) _controller.loadMore();
    });
  }

  @override
  void dispose() {
    _text.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _search(String text) {
    _text.text = text;
    _focus.unfocus();
    ref.read(recentSearchesProvider.notifier).add(text);
    setState(() => _suggesting = false);
    _controller.setText(text);
  }

  void _apply(SearchFilters filters) {
    setState(() => _suggesting = false);
    _controller.setFilters(filters);
  }

  Future<void> _pickSort(SearchFilters filters) async {
    final sort = await showModalBottomSheet<BusinessSort>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final s in BusinessSort.values)
              ListTile(
                title: Text(s.label),
                trailing: filters.sort == s ? Icon(Icons.check_rounded, color: context.scheme.primary) : null,
                onTap: () => Navigator.pop(context, s),
              ),
          ],
        ),
      ),
    );
    if (sort == null || !mounted) return;
    if (sort == BusinessSort.nearest && ref.read(currentLocationProvider) == null) {
      try {
        await ref.read(currentLocationProvider.notifier).request();
      } catch (e) {
        if (mounted) showFailure(context, e);
        return;
      }
    }
    _apply(filters.copyWith(sort: sort));
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider(widget.initial));
    final f = state.filters;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: Gap.page),
          child: TextField(
            key: const Key('search_field'),
            controller: _text,
            focusNode: _focus,
            autofocus: _suggesting,
            maxLength: 100,
            textInputAction: TextInputAction.search,
            onSubmitted: _search,
            onChanged: (v) {
              setState(() => _suggesting = v.trim().isEmpty && f.category == null);
              _controller.setText(v);
            },
            decoration: InputDecoration(
              hintText: f.category == null ? 'Ne arıyorsun?' : '${f.category!.name} içinde ara',
              counterText: '',
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: Gap.md),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _text.text.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Temizle',
                      onPressed: () {
                        _text.clear();
                        setState(() => _suggesting = f.category == null);
                        _controller.setText('');
                      },
                      icon: const Icon(Icons.close_rounded),
                    ),
            ),
          ),
        ),
      ),
      body: _suggesting
          ? _Suggestions(
              onSearch: _search,
              onFilters: (c) => _apply(f.copyWith(category: c)),
            )
          : Column(
              children: [
                _FilterBar(
                  filters: f,
                  onChanged: _apply,
                  onSort: () => _pickSort(f),
                  onOpenFilters: () async {
                    final next = await showFilterSheet(context, f);
                    if (next != null && mounted) _apply(next);
                  },
                ),
                _ResultHeader(
                  state: state,
                  showMap: _showMap,
                  onToggleMap: () => setState(() {
                    _showMap = !_showMap;
                    _selected = null;
                  }),
                ),
                Expanded(child: _results(state)),
              ],
            ),
    );
  }

  Widget _results(SearchState state) => state.results.when(
    loading: () => const BusinessListSkeleton(),
    error: (e, _) => StateMessage.failure(e, onRetry: _controller.refresh),
    data: (items) {
      if (items.isEmpty) return _empty(state.filters);
      if (_showMap) {
        return Stack(
          children: [
            BusinessMap(
              businesses: items,
              selectedId: _selected?.id,
              fitToBusinesses: true,
              onSelected: (b) => setState(() => _selected = b),
            ),
            if (_selected != null)
              Positioned(
                left: Gap.page,
                right: Gap.page,
                bottom: Gap.xl,
                child: BusinessListTile(business: _selected!),
              ),
          ],
        );
      }
      return ListView.separated(
        key: const Key('search_results'),
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(Gap.page, Gap.xs, Gap.page, Gap.xl),
        itemCount: items.length + (state.nextCursor == null ? 0 : 1),
        separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
        itemBuilder: (context, i) => i == items.length
            ? const Padding(
                padding: EdgeInsets.all(Gap.lg),
                child: Center(child: CircularProgressIndicator()),
              )
            : BusinessListTile(business: items[i]),
      );
    },
  );

  Widget _empty(SearchFilters f) => SingleChildScrollView(
    child: StateMessage(
      icon: Icons.search_off_rounded,
      title: 'Sonuç bulunamadı',
      message: f.hometown != null
          ? '${hometownAdjective(f.hometown!.cityName)} işletmelerde eşleşme yok. Tüm işletmelere bakabilirsin.'
          : 'Farklı bir kelime dene veya filtreleri azalt.',
      actionLabel: f.hometown != null ? 'Tüm memleketleri göster' : 'Filtreleri temizle',
      onAction: () =>
          _apply(f.hometown != null ? f.copyWith(hometown: null) : SearchFilters(text: f.text, category: f.category)),
    ),
  );
}

class _ResultHeader extends StatelessWidget {
  const _ResultHeader({required this.state, required this.showMap, required this.onToggleMap});
  final SearchState state;
  final bool showMap;
  final VoidCallback onToggleMap;

  @override
  Widget build(BuildContext context) {
    final count = state.results.value?.length;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Gap.page, 0, Gap.sm, 0),
      child: Row(
        children: [
          Expanded(
            child: Text(
              count == null ? '' : '$count${state.nextCursor == null ? '' : '+'} sonuç',
              style: context.text.titleSmall,
            ),
          ),
          TextButton.icon(
            onPressed: onToggleMap,
            icon: Icon(showMap ? Icons.view_list_rounded : Icons.map_outlined, size: 20),
            label: Text(showMap ? 'Liste' : 'Harita'),
          ),
        ],
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({required this.filters, required this.onChanged, required this.onSort, required this.onOpenFilters});
  final SearchFilters filters;
  final ValueChanged<SearchFilters> onChanged;
  final VoidCallback onSort;
  final VoidCallback onOpenFilters;

  @override
  Widget build(BuildContext context) {
    final f = filters;
    Widget removable(String label, SearchFilters without) => InputChip(
      label: Text(label),
      onDeleted: () => onChanged(without),
      deleteButtonTooltipMessage: '$label filtresini kaldır',
      backgroundColor: context.colors.primaryLight,
      side: BorderSide.none,
      labelStyle: context.text.labelLarge?.copyWith(color: context.scheme.onPrimaryContainer),
      deleteIconColor: context.scheme.onPrimaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 9),
    );
    final chips = [
      ActionChip(
        key: const Key('open_filters'),
        avatar: const Icon(Icons.tune_rounded, size: 18),
        label: Text(f.activeCount == 0 ? 'Filtrele' : 'Filtrele (${f.activeCount})'),
        onPressed: onOpenFilters,
      ),
      ActionChip(avatar: const Icon(Icons.swap_vert_rounded, size: 18), label: Text(f.sort.label), onPressed: onSort),
      if (f.category != null) removable(f.category!.name, f.copyWith(category: null)),
      if (f.hometown != null) removable(hometownAdjective(f.hometown!.cityName), f.copyWith(hometown: null)),
      if (f.place != null) removable(f.place!.label, f.copyWith(place: null)),
      if (f.radiusMeters != null) removable('${f.radiusMeters! ~/ 1000} km', f.copyWith(radiusMeters: null)),
      if (f.minimumRating != null)
        removable('${formatRating(f.minimumRating!)}+ puan', f.copyWith(minimumRating: null)),
      if (f.openNow) removable('Şu anda açık', f.copyWith(openNow: false)),
      if (f.verifiedOnly) removable('Doğrulanmış', f.copyWith(verifiedOnly: false)),
      if (f.hasCampaign) removable('Kampanyalı', f.copyWith(hasCampaign: false)),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, 0),
      child: Row(spacing: Gap.sm, children: chips),
    );
  }
}

class _Suggestions extends ConsumerWidget {
  const _Suggestions({required this.onSearch, required this.onFilters});
  final ValueChanged<String> onSearch;
  final ValueChanged<Category> onFilters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider);
    final categories = ref.watch(mainCategoriesProvider).value ?? const [];
    final viewed = ref.watch(businessRepositoryProvider).recentlyViewed();
    return ListView(
      padding: const EdgeInsets.fromLTRB(Gap.page, Gap.sm, Gap.page, Gap.xl),
      children: [
        if (recent.isNotEmpty) ...[
          Row(
            children: [
              Expanded(child: Text('Son aramalar', style: context.text.titleMedium)),
              TextButton(onPressed: ref.read(recentSearchesProvider.notifier).clear, child: const Text('Temizle')),
            ],
          ),
          for (final s in recent)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.history_rounded),
              title: Text(s),
              onTap: () => onSearch(s),
            ),
          const SizedBox(height: Gap.lg),
        ],
        Text('Popüler kategoriler', style: context.text.titleMedium),
        const SizedBox(height: Gap.md),
        Wrap(
          spacing: Gap.sm,
          runSpacing: Gap.sm,
          children: [
            for (final c in categories.take(10))
              ActionChip(
                avatar: Icon(categoryIcon(c.iconKey), size: 18, color: categoryColors(context, c.colorKey).foreground),
                label: Text(c.name),
                onPressed: () => onFilters(c),
              ),
          ],
        ),
        const SizedBox(height: Gap.xl),
        Text('Örnek aramalar', style: context.text.titleMedium),
        for (final s in const ['fren balata', 'cağ kebap', 'su kaçağı'])
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.search_rounded),
            title: Text(s),
            onTap: () => onSearch(s),
          ),
        if (viewed.isNotEmpty) ...[
          const SizedBox(height: Gap.lg),
          Text('Son görüntülenenler', style: context.text.titleMedium),
          const SizedBox(height: Gap.md),
          for (final b in viewed) ...[
            BusinessListTile(
              business: b,
              onTap: () => context.push('/business/${b.id}', extra: b),
            ),
            const SizedBox(height: Gap.md),
          ],
        ],
      ],
    );
  }
}
