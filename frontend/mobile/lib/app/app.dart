import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/settings/preferences.dart';
import 'config/app_config.dart';
import 'providers.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

class BizimOraliApp extends ConsumerStatefulWidget {
  const BizimOraliApp({super.key});

  @override
  ConsumerState<BizimOraliApp> createState() => _BizimOraliAppState();
}

class _BizimOraliAppState extends ConsumerState<BizimOraliApp> {
  @override
  void initState() {
    super.initState();
    ref.read(authRepositoryProvider).passwordRecovery.listen((_) {
      // push değil: giriş ekranı oturum açılınca kendini kapatır ve üstteki sayfayı da götürürdü.
      ref.read(routerProvider).go('/new-password');
    }, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final isDemo = ref.watch(appConfigProvider).isDemo;
    return MaterialApp.router(
      title: 'BizimOralı',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ref.watch(preferencesProvider.select((p) => p.themeMode)),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) => isDemo
          ? Banner(message: 'DEMO', location: BannerLocation.topEnd, color: const Color(0xFFB4530A), child: child)
          : child!,
    );
  }
}
