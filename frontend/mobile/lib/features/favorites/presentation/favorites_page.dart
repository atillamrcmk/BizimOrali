import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../shared/widgets/feedback.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../business/domain/business.dart';
import '../../business/presentation/widgets/business_card.dart';
import 'favorites_controller.dart';

class FavoritesPage extends ConsumerStatefulWidget {
  const FavoritesPage({super.key});

  @override
  ConsumerState<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends ConsumerState<FavoritesPage> {
  String? _category;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Favorilerim')),
    body: ref.watch(currentUserProvider) == null
        ? StateMessage(
            icon: Icons.favorite_outline_rounded,
            title: 'Favorilerini kaydet',
            message: 'Beğendiğin işletmelere her cihazından ulaşmak için giriş yap.',
            actionLabel: 'Giriş yap',
            onAction: () => context.push('/login'),
          )
        : switch (ref.watch(favoritesProvider)) {
            AsyncData(:final value) when value.isEmpty => StateMessage(
              icon: Icons.favorite_outline_rounded,
              title: 'Henüz favorin yok',
              message: 'İşletme kartındaki kalbe dokunarak buraya ekleyebilirsin.',
              actionLabel: 'İşletmeleri keşfet',
              onAction: () => context.push('/search'),
            ),
            AsyncData(:final value) => _list(context, value),
            AsyncError(:final error) => StateMessage.failure(error, onRetry: () => ref.invalidate(favoritesProvider)),
            _ => const BusinessListSkeleton(),
          },
  );

  Widget _list(BuildContext context, List<BusinessSummary> items) {
    final categories = {for (final b in items) b.categoryName}.toList()..sort();
    final selected = categories.contains(_category) ? _category : null;
    final shown = selected == null ? items : items.where((b) => b.categoryName == selected).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (categories.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: Gap.xs),
            child: Row(
              spacing: Gap.sm,
              children: [
                ChoiceChip(
                  label: const Text('Tümü'),
                  selected: selected == null,
                  onSelected: (_) => setState(() => _category = null),
                ),
                for (final c in categories)
                  ChoiceChip(label: Text(c), selected: selected == c, onSelected: (_) => setState(() => _category = c)),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.refresh(favoritesProvider.future),
            child: ListView.separated(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, Gap.xl),
              itemCount: shown.length,
              separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
              itemBuilder: (_, i) => BusinessListTile(business: shown[i]),
            ),
          ),
        ),
      ],
    );
  }
}
