import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/tokens.dart';
import '../../shared/widgets/brand.dart';
import '../auth/presentation/auth_controller.dart';
import '../settings/preferences.dart';

/// Oturum bootstrap'ta yüklendi; burada yalnızca kısa giriş animasyonu biter bitmez yönlendirilir.
class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 550));

  @override
  void initState() {
    super.initState();
    ref.read(currentUserProvider);
    _controller.forward().whenComplete(() {
      if (!mounted) return;
      final prefs = ref.read(preferencesProvider);
      context.go(
        !prefs.onboardingDone
            ? '/onboarding'
            : !prefs.placesDone
            ? '/places'
            : '/home',
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: FadeTransition(
        opacity: CurvedAnimation(parent: _controller, curve: Curves.easeOut),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandLogo(size: 40),
            const SizedBox(height: Gap.lg),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Gap.xxl),
              child: Text(
                'Nerede olursan ol, bir hemşehrin vardır.',
                textAlign: TextAlign.center,
                style: context.text.bodyLarge?.copyWith(color: context.colors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
