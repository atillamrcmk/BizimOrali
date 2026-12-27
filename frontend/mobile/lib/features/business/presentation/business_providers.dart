import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/providers.dart';
import '../../../core/services/location_service.dart';
import '../../auth/presentation/auth_controller.dart';
import '../domain/business.dart';

final businessDetailProvider = FutureProvider.autoDispose.family<BusinessDetail, String>((ref, id) {
  ref.watch(currentUserProvider); // is_member kullanıcıya göre değişir
  return ref.watch(businessRepositoryProvider).details(id, origin: ref.watch(currentLocationProvider));
});
