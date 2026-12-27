import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../errors/failure.dart';

/// Harici bağlantıların tek çıkış noktası; yalnızca izin verilen şemalar açılır.
class ExternalLauncher {
  const ExternalLauncher();
  static const _allowedSchemes = {'https', 'http', 'tel'};

  static Uri callUri(String phone) => Uri(scheme: 'tel', path: phone);
  static Uri whatsappUri(String phone) => Uri.https('wa.me', '/${phone.replaceAll(RegExp('[^0-9]'), '')}');
  static Uri instagramUri(String name) => Uri.https('www.instagram.com', '/$name');

  /// API anahtarı istemeyen evrensel yol tarifi bağlantısı; harita uygulaması yoksa tarayıcı açılır.
  static Uri directionsUri(double latitude, double longitude) =>
      Uri.https('www.google.com', '/maps/dir/', {'api': '1', 'destination': '$latitude,$longitude'});

  Future<void> open(Uri uri) async {
    if (!_allowedSchemes.contains(uri.scheme)) throw const ValidationFailure('Bu bağlantı açılamıyor.');
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok) throw const ValidationFailure('Bu işlem için uygun bir uygulama bulunamadı.');
  }
}

final externalLauncherProvider = Provider<ExternalLauncher>((ref) => const ExternalLauncher());
