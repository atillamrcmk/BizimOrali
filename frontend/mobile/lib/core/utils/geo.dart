import 'dart:math';

class GeoPoint {
  const GeoPoint(this.latitude, this.longitude);
  final double latitude;
  final double longitude;

  /// Haversine; demo modu ve yerel gösterim içindir. Bağlı modda mesafeyi PostGIS hesaplar.
  double distanceTo(GeoPoint other) {
    const r = 6371008.8;
    final dLat = (other.latitude - latitude) * pi / 180;
    final dLng = (other.longitude - longitude) * pi / 180;
    final a = pow(sin(dLat / 2), 2) + cos(latitude * pi / 180) * cos(other.latitude * pi / 180) * pow(sin(dLng / 2), 2);
    return 2 * r * asin(sqrt(a));
  }

  @override
  bool operator ==(Object other) => other is GeoPoint && other.latitude == latitude && other.longitude == longitude;
  @override
  int get hashCode => Object.hash(latitude, longitude);
}

class GeoBounds {
  const GeoBounds(this.south, this.west, this.north, this.east);
  final double south, west, north, east;

  bool contains(double lat, double lng) => lat >= south && lat <= north && lng >= west && lng <= east;
}
