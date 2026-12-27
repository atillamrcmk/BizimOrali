import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../business/presentation/business_providers.dart';
import '../domain/managed_business.dart';

final myBusinessesProvider = FutureProvider.autoDispose<List<MyBusiness>>((ref) async {
  if (ref.watch(currentUserProvider) == null) return const [];
  return ref.watch(businessManagementRepositoryProvider).myBusinesses();
});

final managedBusinessProvider = FutureProvider.autoDispose.family<ManagedBusiness, String>((ref, id) {
  ref.watch(currentUserProvider);
  return ref.watch(businessManagementRepositoryProvider).load(id);
});

final businessStatisticsProvider = FutureProvider.autoDispose.family<BusinessStatistics, String>(
  (ref, id) => ref.watch(businessManagementRepositoryProvider).statistics(id),
);

void refreshManaged(WidgetRef ref, String id) {
  ref
    ..invalidate(managedBusinessProvider(id))
    ..invalidate(myBusinessesProvider)
    ..invalidate(businessDetailProvider(id));
}
