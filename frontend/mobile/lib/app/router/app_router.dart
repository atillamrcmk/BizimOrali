import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../features/auth/presentation/login_page.dart';
import '../../features/auth/presentation/password_pages.dart';
import '../../features/auth/presentation/register_page.dart';
import '../../features/business/domain/business.dart';
import '../../features/business/presentation/pages/business_detail_page.dart';
import '../../features/business_management/presentation/pages/business_dashboard_page.dart';
import '../../features/business_management/presentation/pages/business_form_page.dart';
import '../../features/business_management/presentation/pages/my_businesses_page.dart';
import '../../features/favorites/presentation/favorites_page.dart';
import '../../features/home/presentation/categories_page.dart';
import '../../features/home/presentation/home_page.dart';
import '../../features/map/presentation/map_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/onboarding/presentation/places_page.dart';
import '../../features/profile/presentation/edit_profile_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/reviews/domain/review.dart';
import '../../features/reviews/presentation/my_reviews_page.dart';
import '../../features/reviews/presentation/review_form_page.dart';
import '../../features/reviews/presentation/reviews_page.dart';
import '../../features/search/domain/search_filters.dart';
import '../../features/search/presentation/search_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/splash/splash_page.dart';
import 'main_shell.dart';

GoRoute _page(String path, Widget Function(GoRouterState state) build) =>
    GoRoute(path: path, builder: (_, state) => build(state));

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: '/splash',
    routes: [
      _page('/splash', (_) => const SplashPage()),
      _page('/onboarding', (_) => const OnboardingPage()),
      _page('/places', (_) => const PlacesPage()),
      _page('/login', (_) => const LoginPage()),
      _page('/register', (_) => const RegisterPage()),
      _page('/forgot-password', (_) => const ForgotPasswordPage()),
      _page('/new-password', (_) => const NewPasswordPage()),
      _page('/categories', (_) => const CategoriesPage()),
      _page('/search', (s) => SearchPage(initial: s.extra as SearchFilters? ?? const SearchFilters())),
      _page(
        '/business/:id',
        (s) => BusinessDetailPage(id: s.pathParameters['id']!, preview: s.extra as BusinessSummary?),
      ),
      _page('/business/:id/reviews', (s) => ReviewsPage(businessId: s.pathParameters['id']!)),
      _page(
        '/business/:id/review',
        (s) => ReviewFormPage(businessId: s.pathParameters['id']!, existing: s.extra as MyReview?),
      ),
      _page('/my-reviews', (_) => const MyReviewsPage()),
      _page('/edit-profile', (_) => const EditProfilePage()),
      _page('/settings', (_) => const SettingsPage()),
      _page('/my-businesses', (_) => const MyBusinessesPage()),
      _page('/business-form', (s) => BusinessFormPage(businessId: s.uri.queryParameters['id'])),
      _page('/manage/:id', (s) => BusinessDashboardPage(businessId: s.pathParameters['id']!)),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [_page('/home', (_) => const HomePage())]),
          StatefulShellBranch(routes: [_page('/map', (_) => const MapPage())]),
          StatefulShellBranch(routes: [_page('/favorites', (_) => const FavoritesPage())]),
          StatefulShellBranch(routes: [_page('/profile', (_) => const ProfilePage())]),
        ],
      ),
    ],
    errorBuilder: (context, _) => Scaffold(
      appBar: AppBar(),
      body: Center(
        child: TextButton(onPressed: () => context.go('/home'), child: const Text('Ana sayfaya dön')),
      ),
    ),
  );
  ref.onDispose(router.dispose);
  return router;
});
