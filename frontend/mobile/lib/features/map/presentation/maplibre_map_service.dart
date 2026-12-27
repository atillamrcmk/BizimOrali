import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:maplibre_gl/maplibre_gl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/utils/geo.dart';
import '../domain/map_service.dart';

class MapLibreMapService implements MapService {
  const MapLibreMapService(this.styleUrl);
  final String styleUrl;

  @override
  bool get isAvailable => true;
  @override
  Widget build(MapViewOptions options) => _MapLibreView(styleUrl: styleUrl, options: options);
}

const _source = 'businesses', _clusterLayer = 'clusters', _countLayer = 'cluster-count', _markerLayer = 'markers';
const _userSource = 'user', _userLayer = 'user-dot';

class _MapLibreView extends StatefulWidget {
  const _MapLibreView({required this.styleUrl, required this.options});
  final String styleUrl;
  final MapViewOptions options;

  @override
  State<_MapLibreView> createState() => _MapLibreViewState();
}

class _MapLibreViewState extends State<_MapLibreView> implements MapCommands {
  MapLibreMapController? _map;
  bool _styleReady = false;
  final _images = <String>{};

  @override
  void didUpdateWidget(_MapLibreView old) {
    super.didUpdateWidget(old);
    if (!listEquals(old.options.markers, widget.options.markers) ||
        old.options.selectedId != widget.options.selectedId) {
      unawaited(_syncMarkers());
    }
    if (old.options.userLocation != widget.options.userLocation) unawaited(_syncUser());
  }

  void _onCreated(MapLibreMapController map) {
    _map = map;
    map.onFeatureTapped.add((_, coordinates, id, layerId, _) {
      if (layerId == _markerLayer) {
        widget.options.onMarkerTap?.call(id);
      } else if (layerId == _clusterLayer || layerId == _countLayer) {
        final zoom = map.cameraPosition?.zoom ?? 11;
        map.animateCamera(CameraUpdate.newLatLngZoom(coordinates, min(zoom + 2, 17)));
      }
    });
  }

  Future<void> _onStyleLoaded() async {
    final map = _map;
    if (map == null || !mounted) return;
    final primary = _hex(context.scheme.primary);
    _images.clear();
    await map.addSource(
      _source,
      GeojsonSourceProperties(data: _collection(const []), cluster: true, clusterRadius: 52, clusterMaxZoom: 13),
    );
    await map.addCircleLayer(
      _source,
      _clusterLayer,
      CircleLayerProperties(
        circleColor: primary,
        circleRadius: [
          'step',
          ['get', 'point_count'],
          19,
          10,
          23,
          40,
          28,
        ],
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3,
      ),
      filter: ['has', 'point_count'],
    );
    await map.addSymbolLayer(
      _source,
      _countLayer,
      const SymbolLayerProperties(
        textField: ['get', 'point_count_abbreviated'],
        textFont: ['Noto Sans Regular'],
        textSize: 14,
        textColor: '#FFFFFF',
        textAllowOverlap: true,
      ),
      filter: ['has', 'point_count'],
    );
    await map.addSymbolLayer(
      _source,
      _markerLayer,
      const SymbolLayerProperties(
        iconImage: ['get', 'icon'],
        iconAnchor: 'bottom',
        iconAllowOverlap: true,
        iconSize: 1,
        symbolSortKey: ['get', 'order'],
      ),
      filter: [
        '!',
        ['has', 'point_count'],
      ],
    );
    await map.addSource(_userSource, GeojsonSourceProperties(data: _collection(const [])));
    await map.addCircleLayer(
      _userSource,
      _userLayer,
      const CircleLayerProperties(
        circleColor: '#1F6FEB',
        circleRadius: 7,
        circleStrokeColor: '#FFFFFF',
        circleStrokeWidth: 3,
      ),
      enableInteraction: false,
      belowLayerId: _clusterLayer,
    );
    if (!mounted) return;
    _styleReady = true;
    await _syncMarkers();
    await _syncUser();
    widget.options.onReady?.call(this);
    await _onIdle();
  }

  Map<String, dynamic> _collection(List<Map<String, dynamic>> features) => {
    'type': 'FeatureCollection',
    'features': features,
  };

  Map<String, dynamic> _feature(String id, GeoPoint p, [Map<String, dynamic> properties = const {}]) => {
    'type': 'Feature',
    'id': id,
    'properties': properties,
    'geometry': {
      'type': 'Point',
      'coordinates': [p.longitude, p.latitude],
    },
  };

  Future<void> _syncMarkers() async {
    final map = _map;
    if (map == null || !_styleReady || !mounted) return;
    final options = widget.options;
    final ratio = MediaQuery.devicePixelRatioOf(context);
    final primary = context.scheme.primary, selected = context.colors.star;
    final features = <Map<String, dynamic>>[];
    for (final m in options.markers) {
      final isSelected = m.id == options.selectedId;
      final icon = 'pin-${m.label}-$isSelected';
      if (_images.add(icon)) {
        await map.addImage(icon, await _drawPin(m.label, isSelected ? selected : primary, ratio), false, ratio);
      }
      features.add(_feature(m.id, m.position, {'icon': icon, 'order': isSelected ? 1 : 0}));
    }
    if (mounted) await map.setGeoJsonSource(_source, _collection(features));
  }

  Future<void> _syncUser() async {
    final map = _map, user = widget.options.userLocation;
    if (map == null || !_styleReady) return;
    await map.setGeoJsonSource(_userSource, _collection([if (user != null) _feature('user', user)]));
  }

  Future<void> _onIdle() async {
    final map = _map;
    if (map == null || !_styleReady || widget.options.onIdle == null) return;
    final r = await map.getVisibleRegion();
    final camera = await map.queryCameraPosition();
    if (!mounted) return;
    final bounds = GeoBounds(r.southwest.latitude, r.southwest.longitude, r.northeast.latitude, r.northeast.longitude);
    final center = camera == null
        ? GeoPoint((bounds.south + bounds.north) / 2, (bounds.west + bounds.east) / 2)
        : GeoPoint(camera.target.latitude, camera.target.longitude);
    widget.options.onIdle!(bounds, center);
  }

  @override
  Future<void> moveTo(GeoPoint point, {double? zoom}) async =>
      _map?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(point.latitude, point.longitude), zoom ?? 14));

  @override
  Future<void> zoomBy(double delta) async => _map?.animateCamera(CameraUpdate.zoomBy(delta));

  @override
  Future<void> fit(List<GeoPoint> points) async {
    if (points.isEmpty) return;
    if (points.length == 1) return moveTo(points.single);
    final lats = points.map((p) => p.latitude), lngs = points.map((p) => p.longitude);
    await _map?.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(lats.reduce(min), lngs.reduce(min)),
          northeast: LatLng(lats.reduce(max), lngs.reduce(max)),
        ),
        left: 48,
        right: 48,
        top: 64,
        bottom: 64,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final o = widget.options;
    return MapLibreMap(
      styleString: widget.styleUrl,
      initialCameraPosition: CameraPosition(target: LatLng(o.center.latitude, o.center.longitude), zoom: o.zoom),
      onMapCreated: _onCreated,
      onStyleLoadedCallback: _onStyleLoaded,
      onCameraIdle: _onIdle,
      onMapClick: (_, p) => o.onTap?.call(GeoPoint(p.latitude, p.longitude)),
      // SurfaceView, üstte sistem penceresi açılıp kapanınca siyah kalabiliyor.
      androidView: const AndroidMapView(surface: AndroidMapSurface.textureView),
      trackCameraPosition: true,
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      compassEnabled: false,
      attributionButtonPosition: AttributionButtonPosition.bottomLeft,
      gestureRecognizers: {Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new)},
    );
  }
}

String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// "★ 4,8" yazılı balon. Yazı boyutuna göre genişler, cihaz çözünürlüğünde çizilir.
Future<Uint8List> _drawPin(String label, Color color, double ratio) async {
  final text = TextPainter(
    text: TextSpan(
      children: [
        TextSpan(
          text: String.fromCharCode(Icons.star_rounded.codePoint),
          style: TextStyle(
            fontFamily: Icons.star_rounded.fontFamily,
            package: Icons.star_rounded.fontPackage,
            fontSize: 15,
          ),
        ),
        TextSpan(text: ' $label'),
      ],
      style: const TextStyle(fontFamily: 'Manrope', fontSize: 13.5, fontWeight: FontWeight.w800, color: Colors.white),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  const height = 30.0, tail = 8.0, border = 2.0;
  final width = text.width + 20;
  final size = Size(width + border * 2, height + tail + border * 2);
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder)..scale(ratio);
  final shape = Path()
    ..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(border, border, width, height), const Radius.circular(15)));
  final pointer = Path()
    ..moveTo(size.width / 2 - 7, height + border - 1)
    ..lineTo(size.width / 2, height + tail + border)
    ..lineTo(size.width / 2 + 7, height + border - 1)
    ..close();
  final outline = Path.combine(PathOperation.union, shape, pointer);
  canvas
    ..drawPath(
      outline,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = border * 2,
    )
    ..drawPath(outline, Paint()..color = color);
  text.paint(canvas, Offset((size.width - text.width) / 2, border + (height - text.height) / 2));
  final image = await recorder.endRecording().toImage((size.width * ratio).ceil(), (size.height * ratio).ceil());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}
