import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../shared/design_system/category_style.dart';
import '../../../shared/widgets/feedback.dart';
import '../../reference/reference_providers.dart';
import '../../settings/preferences.dart';
import 'home_providers.dart';

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Kategoriler')),
    body: ref
        .watch(mainCategoriesProvider)
        .when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => StateMessage.failure(e, onRetry: () => ref.invalidate(categoriesProvider)),
          data: (categories) => ListView.separated(
            padding: const EdgeInsets.only(bottom: Gap.xl),
            itemCount: categories.length,
            separatorBuilder: (_, _) => const Divider(indent: 76),
            itemBuilder: (context, i) {
              final c = categories[i];
              final colors = categoryColors(context, c.colorKey);
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: Gap.page, vertical: 4),
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: colors.background, borderRadius: BorderRadius.circular(Radii.sm)),
                  child: Icon(categoryIcon(c.iconKey), color: colors.foreground, size: 22),
                ),
                title: Text(c.name),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(
                  '/search',
                  extra: homeFilters(
                    HomeSection.featured,
                    ref.read(preferencesProvider),
                    hasLocation: false,
                  ).copyWith(category: c),
                ),
              );
            },
          ),
        ),
  );
}
