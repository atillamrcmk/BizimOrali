import 'package:flutter/widgets.dart';

import '../../../core/utils/geo.dart';

/// Haritaya çizilecek, harita SDK'sından bağımsız işaretçi.
class BusinessMapMarker {
  const BusinessMapMarker({required this.id, required this.position, required this.label});
  final String id;
  final GeoPoint position;

  /// Balonun üstündeki puan; yorum yoksa "Yeni".
  final String label;
}

/// Sayfanın haritayı yönetmek için kullandığı komutlar.
abstract interface class MapCommands {
  Future<void> moveTo(GeoPoint point, {double? zoom});
  Future<void> fit(List<GeoPoint> points);
  Future<void> zoomBy(double delta);
}

class MapViewOptions {
  const MapViewOptions({
    required this.center,
    this.zoom = 11,
    this.markers = const [],
    this.selectedId,
    this.userLocation,
    this.onReady,
    this.onMarkerTap,
    this.onTap,
    this.onIdle,
  });
  final GeoPoint center;
  final double zoom;
  final List<BusinessMapMarker> markers;
  final String? selectedId;
  final GeoPoint? userLocation;
  final ValueChanged<MapCommands>? onReady;
  final ValueChanged<String>? onMarkerTap;
  final ValueChanged<GeoPoint>? onTap;

  /// Hareket bitince görünür alan ve merkez.
  final void Function(GeoBounds bounds, GeoPoint center)? onIdle;
}

/// Sağlayıcı soyutlaması. Google Maps eklemek için bu arayüzü uygulayıp
/// `mapServiceProvider` içinde MAP_PROVIDER değerine bağlamak yeterlidir.
abstract interface class MapService {
  bool get isAvailable;
  Widget build(MapViewOptions options);
}
