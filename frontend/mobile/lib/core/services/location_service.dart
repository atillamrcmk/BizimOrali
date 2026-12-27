import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../errors/failure.dart';
import '../utils/geo.dart';

/// Konum yalnızca kullanıcı isteyince okunur, bellekte tutulur, hiçbir yere kaydedilmez.
class LocationService {
  const LocationService();

  /// İzin daha önce verildiyse sormadan konumu döner; verilmediyse null.
  Future<GeoPoint?> currentIfAllowed() async {
    final permission = await Geolocator.checkPermission();
    if (permission != LocationPermission.always && permission != LocationPermission.whileInUse) return null;
    try {
      return await _read(quiet: true);
    } on Failure {
      return null;
    }
  }

  Future<GeoPoint> request() async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.deniedForever) {
      throw const LocationFailure('Konum izni kapalı. Telefon ayarlarından açabilir veya şehir seçebilirsin.');
    }
    if (permission == LocationPermission.denied) throw const LocationFailure();
    return _read();
  }

  /// Google'ın "konum doğruluğu" penceresini reddeden veya Play Hizmetleri olmayan telefonda
  /// Android'in kendi konum servisine düşer. [quiet] bu pencereyi hiç açtırmaz.
  Future<GeoPoint> _read({bool quiet = false}) async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationFailure('Telefonunun konum servisi kapalı.');
    }
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;
    if (!quiet || !isAndroid) {
      try {
        return await _position(const LocationSettings(timeLimit: Duration(seconds: 12)));
      } catch (_) {
        // Aşağıdaki yedek yola geç.
      }
    }
    try {
      if (isAndroid) {
        return await _position(AndroidSettings(forceLocationManager: true, timeLimit: const Duration(seconds: 12)));
      }
    } catch (_) {
      // Son bilinen konumu dene.
    }
    final last = await Geolocator.getLastKnownPosition(forceAndroidLocationManager: isAndroid);
    if (last != null) return GeoPoint(last.latitude, last.longitude);
    throw const LocationFailure('Konumun alınamadı. Şehir seçerek devam edebilirsin.');
  }

  Future<GeoPoint> _position(LocationSettings settings) async {
    final p = await Geolocator.getCurrentPosition(locationSettings: settings);
    return GeoPoint(p.latitude, p.longitude);
  }

  Future<void> openSettings() => Geolocator.openAppSettings();
}

final locationServiceProvider = Provider<LocationService>((ref) => const LocationService());

/// Bu oturumda bilinen konum; null ise mesafe gösterilmez.
class CurrentLocation extends Notifier<GeoPoint?> {
  @override
  GeoPoint? build() {
    Future(() async {
      final point = await ref.read(locationServiceProvider).currentIfAllowed();
      if (ref.mounted && point != null) state = point;
    });
    return null;
  }

  Future<GeoPoint> request() async => state = await ref.read(locationServiceProvider).request();
}

final currentLocationProvider = NotifierProvider<CurrentLocation, GeoPoint?>(CurrentLocation.new);
