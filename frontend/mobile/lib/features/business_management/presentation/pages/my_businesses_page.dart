import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../shared/widgets/feedback.dart';
import '../../../../shared/widgets/remote_image.dart';
import '../../domain/managed_business.dart';
import '../management_providers.dart';

class StatusLabel extends StatelessWidget {
  const StatusLabel({super.key, required this.status});
  final BusinessStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BusinessStatus.approved => context.colors.success,
      BusinessStatus.pendingReview => context.colors.warning,
      BusinessStatus.rejected || BusinessStatus.suspended => context.scheme.error,
      _ => context.colors.textSecondary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
      child: Text(
        status.label,
        style: context.text.labelMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class MyBusinessesPage extends ConsumerWidget {
  const MyBusinessesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('İşletmelerim')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => context.push('/business-form'),
      icon: const Icon(Icons.add_rounded),
      label: const Text('İşletme ekle'),
    ),
    body: switch (ref.watch(myBusinessesProvider)) {
      AsyncData(:final value) when value.isEmpty => const StateMessage(
        icon: Icons.storefront_outlined,
        title: 'Henüz işletmen yok',
        message: 'İşletmeni ekle, hemşehrilerin seni kolayca bulsun.',
      ),
      AsyncData(:final value) => RefreshIndicator(
        onRefresh: () => ref.refresh(myBusinessesProvider.future),
        child: ListView.separated(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(Gap.page, Gap.md, Gap.page, 96),
          itemCount: value.length,
          separatorBuilder: (_, _) => const SizedBox(height: Gap.md),
          itemBuilder: (context, i) {
            final b = value[i];
            return Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/manage/${b.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(Gap.md),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(Radii.sm),
                        child: SizedBox.square(
                          dimension: 64,
                          child: CategoryArt(icon: b.categoryIcon, color: b.categoryColor, iconSize: 28),
                        ),
                      ),
                      const SizedBox(width: Gap.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(b.name, style: context.text.titleSmall),
                            Text([b.categoryName, b.district].nonNulls.join(' · '), style: context.text.bodySmall),
                            StatusLabel(status: b.status),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
      AsyncError(:final error) => StateMessage.failure(error, onRetry: () => ref.invalidate(myBusinessesProvider)),
      _ => const Center(child: CircularProgressIndicator()),
    },
  );
}
