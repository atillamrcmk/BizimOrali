import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import 'domain/reference.dart';

final citiesProvider = FutureProvider<List<City>>((ref) => ref.watch(referenceRepositoryProvider).cities());
final districtsProvider = FutureProvider.family<List<District>, int>(
  (ref, cityId) => ref.watch(referenceRepositoryProvider).districts(cityId),
);
final categoriesProvider = FutureProvider<List<Category>>((ref) => ref.watch(referenceRepositoryProvider).categories());
final mainCategoriesProvider = Provider<AsyncValue<List<Category>>>(
  (ref) => ref.watch(categoriesProvider).whenData((all) => all.where((c) => c.parentId == null).toList()),
);
