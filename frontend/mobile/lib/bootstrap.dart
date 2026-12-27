import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/app.dart';
import 'app/config/app_config.dart';
import 'app/theme/app_theme.dart';
import 'core/network/supabase_providers.dart';
import 'core/storage/local_store.dart';
import 'shared/widgets/feedback.dart';

/// [overrides] yalnızca uçtan uca testin konum ve dış uygulama servislerini değiştirmesi içindir.
Future<void> bootstrap({List<Override> overrides = const []}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');
  final config = AppConfig.fromEnvironment();
  if (config.problem case final problem?) {
    runApp(_ConfigurationError(problem));
    return;
  }
  final prefs = await SharedPreferences.getInstance();
  if (!config.isDemo) {
    await Supabase.initialize(
      url: config.supabaseUrl,
      publishableKey: config.supabasePublishableKey,
      authOptions: FlutterAuthClientOptions(localStorage: SecureSessionStorage()),
      debug: false,
    );
  }
  runApp(
    ProviderScope(
      // Riverpod'un otomatik yeniden denemesi kapalı: başarısız istek sınırsız tekrarlanmaz,
      // kullanıcı "Tekrar dene" ile başlatır.
      retry: (_, _) => null,
      overrides: [
        appConfigProvider.overrideWithValue(config),
        localStoreProvider.overrideWithValue(LocalStore(prefs)),
        ...overrides,
      ],
      child: const BizimOraliApp(),
    ),
  );
}

class _ConfigurationError extends StatelessWidget {
  const _ConfigurationError(this.problem);
  final String problem;

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(
      body: StateMessage(icon: Icons.settings_rounded, title: 'Yapılandırma eksik', message: problem),
    ),
  );
}
