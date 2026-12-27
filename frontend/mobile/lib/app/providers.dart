import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/demo/demo_repositories.dart';
import '../core/demo/demo_store.dart';
import '../core/network/supabase_providers.dart';
import '../core/storage/local_store.dart';
import '../features/auth/data/supabase_auth_repository.dart';
import '../features/auth/domain/auth.dart';
import '../features/business/data/supabase_business_repository.dart';
import '../features/business/domain/business.dart';
import '../features/business_management/data/supabase_business_management_repository.dart';
import '../features/business_management/domain/managed_business.dart';
import '../features/favorites/data/supabase_favorite_repository.dart';
import '../features/favorites/domain/favorite_repository.dart';
import '../features/profile/data/supabase_profile_repository.dart';
import '../features/profile/domain/profile.dart';
import '../features/reference/data/supabase_reference_repository.dart';
import '../features/reference/domain/reference.dart';
import '../features/reports/data/supabase_report_repository.dart';
import '../features/reports/domain/report.dart';
import '../features/reviews/data/supabase_review_repository.dart';
import '../features/reviews/domain/review.dart';
import 'config/app_config.dart';

/// Bağımlılıkların birleştiği tek yer. Presentation katmanı yalnızca soldaki arayüz
/// tiplerini tanır; REST API'ye geçişte değişecek dosya burasıdır.

final demoStoreProvider = Provider<DemoStore>((ref) => DemoStore());

Provider<T> _repository<T>(T Function(Ref ref) connected, T Function(DemoStore db) demo) =>
    Provider<T>((ref) => ref.watch(appConfigProvider).isDemo ? demo(ref.watch(demoStoreProvider)) : connected(ref));

final referenceRepositoryProvider = _repository<ReferenceRepository>(
  (ref) => SupabaseReferenceRepository(ref.watch(supabaseClientProvider), ref.watch(localStoreProvider)),
  DemoReferenceRepository.new,
);
final businessRepositoryProvider = _repository<BusinessRepository>(
  (ref) => SupabaseBusinessRepository(ref.watch(supabaseClientProvider), ref.watch(localStoreProvider)),
  DemoBusinessRepository.new,
);
final favoriteRepositoryProvider = _repository<FavoriteRepository>(
  (ref) => SupabaseFavoriteRepository(ref.watch(supabaseClientProvider)),
  DemoFavoriteRepository.new,
);
final reviewRepositoryProvider = _repository<ReviewRepository>(
  (ref) => SupabaseReviewRepository(ref.watch(supabaseClientProvider)),
  DemoReviewRepository.new,
);
final authRepositoryProvider = _repository<AuthRepository>(
  (ref) => SupabaseAuthRepository(ref.watch(supabaseClientProvider)),
  DemoAuthRepository.new,
);
final profileRepositoryProvider = _repository<ProfileRepository>(
  (ref) => SupabaseProfileRepository(ref.watch(supabaseClientProvider)),
  DemoProfileRepository.new,
);
final reportRepositoryProvider = _repository<ReportRepository>(
  (ref) => SupabaseReportRepository(ref.watch(supabaseClientProvider)),
  DemoReportRepository.new,
);
final businessManagementRepositoryProvider = _repository<BusinessManagementRepository>(
  (ref) => SupabaseBusinessManagementRepository(ref.watch(supabaseClientProvider)),
  DemoBusinessManagementRepository.new,
);
