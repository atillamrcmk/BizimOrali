import 'package:flutter_riverpod/flutter_riverpod.dart';

enum AppMode { demo, connected }

/// Derleme anında `--dart-define-from-file=config/<ortam>.json` ile verilen genel ayarlar.
/// Buradaki hiçbir değer sır değildir; APK içinden okunabileceği varsayılır.
class AppConfig {
  const AppConfig({
    required this.mode,
    this.environment = 'development',
    this.supabaseUrl = '',
    this.supabasePublishableKey = '',
    this.mapProvider = 'maplibre',
    this.mapStyleUrl = 'https://tiles.openfreemap.org/styles/liberty',
    this.googleAuthEnabled = false,
    this.privacyPolicyUrl = '',
    this.termsUrl = '',
  });

  factory AppConfig.fromEnvironment() {
    const mode = String.fromEnvironment('APP_MODE', defaultValue: 'demo');
    return AppConfig(
      mode: mode == 'connected' ? AppMode.connected : AppMode.demo,
      environment: const String.fromEnvironment('APP_ENV', defaultValue: 'development'),
      supabaseUrl: const String.fromEnvironment('SUPABASE_URL'),
      supabasePublishableKey: const String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY'),
      mapProvider: const String.fromEnvironment('MAP_PROVIDER', defaultValue: 'maplibre'),
      mapStyleUrl: const String.fromEnvironment(
        'MAP_STYLE_URL',
        defaultValue: 'https://tiles.openfreemap.org/styles/liberty',
      ),
      googleAuthEnabled: const bool.fromEnvironment('GOOGLE_AUTH_ENABLED'),
      privacyPolicyUrl: const String.fromEnvironment('PRIVACY_POLICY_URL'),
      termsUrl: const String.fromEnvironment('TERMS_URL'),
    );
  }

  final AppMode mode;
  final String environment;
  final String supabaseUrl;
  final String supabasePublishableKey;
  final String mapProvider;
  final String mapStyleUrl;
  final bool googleAuthEnabled;
  final String privacyPolicyUrl;
  final String termsUrl;

  static const authCallbackUrl = 'com.bizimorali.app://auth-callback';

  bool get isDemo => mode == AppMode.demo;

  /// Eksik veya tehlikeli yapılandırmada açıklama döner. Sessizce demo moda düşülmez.
  String? get problem {
    if (isDemo) return null;
    if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
      return 'Bağlı modda SUPABASE_URL ve SUPABASE_PUBLISHABLE_KEY zorunludur.';
    }
    if (supabasePublishableKey.startsWith('sb_secret_')) {
      return 'Mobil uygulamaya gizli anahtar konulamaz. Publishable key kullanın.';
    }
    return null;
  }
}

final appConfigProvider = Provider<AppConfig>((ref) => throw UnimplementedError('bootstrap içinde verilir'));
