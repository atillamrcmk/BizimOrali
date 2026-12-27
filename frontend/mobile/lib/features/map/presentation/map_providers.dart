import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/config/app_config.dart';
import '../domain/map_service.dart';
import 'maplibre_map_service.dart';

final mapServiceProvider = Provider<MapService>((ref) {
  final config = ref.watch(appConfigProvider);
  return switch (config.mapProvider) {
    'maplibre' when config.mapStyleUrl.isNotEmpty => MapLibreMapService(config.mapStyleUrl),
    _ => const UnavailableMapService(),
  };
});

/// Harita kapalıyken liste ve harici yol tarifi çalışmaya devam eder.
class UnavailableMapService implements MapService {
  const UnavailableMapService();
  @override
  bool get isAvailable => false;
  @override
  Widget build(MapViewOptions options) => const SizedBox.shrink();
}
