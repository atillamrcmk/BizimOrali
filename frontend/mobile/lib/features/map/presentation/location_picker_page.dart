import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/tokens.dart';
import '../../../core/services/location_service.dart';
import '../../../core/utils/geo.dart';
import '../../../shared/widgets/feedback.dart';
import '../domain/map_service.dart';
import 'map_providers.dart';

/// Harita ortasındaki iğneyle konum seçimi. Harita yoksa yalnızca cihaz konumu kullanılabilir.
class LocationPickerPage extends ConsumerStatefulWidget {
  const LocationPickerPage({super.key, required this.initial, this.zoom = 11});
  final GeoPoint initial;
  final double zoom;

  @override
  ConsumerState<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends ConsumerState<LocationPickerPage> {
  MapCommands? _map;
  late GeoPoint _center = widget.initial;

  Future<void> _useDevice() async {
    final point = await ref.read(currentLocationProvider.notifier).request();
    if (!mounted) return;
    if (_map == null) return Navigator.pop(context, point);
    await _map!.moveTo(point, zoom: 17);
  }

  @override
  Widget build(BuildContext context) {
    final service = ref.watch(mapServiceProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('İşletme konumu')),
      body: Column(
        children: [
          Expanded(
            child: !service.isAvailable
                ? const StateMessage(
                    icon: Icons.map_outlined,
                    title: 'Harita kullanılamıyor',
                    message: 'İşletmendeyken "Bulunduğum yer" seçeneğini kullanabilirsin.',
                  )
                : Stack(
                    alignment: Alignment.center,
                    children: [
                      service.build(
                        MapViewOptions(
                          center: widget.initial,
                          zoom: widget.zoom,
                          onReady: (m) => _map = m,
                          onIdle: (_, center) => _center = center,
                        ),
                      ),
                      IgnorePointer(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 44),
                          child: Icon(Icons.location_pin, size: 48, color: context.scheme.primary),
                        ),
                      ),
                    ],
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(Gap.page),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'İğneyi işletmenin girişine getir.',
                    textAlign: TextAlign.center,
                    style: context.text.bodyMedium,
                  ),
                  const SizedBox(height: Gap.md),
                  AsyncButton(
                    label: 'Bulunduğum yer',
                    icon: Icons.my_location_rounded,
                    outlined: true,
                    onPressed: _useDevice,
                  ),
                  if (service.isAvailable) ...[
                    const SizedBox(height: Gap.sm),
                    FilledButton(
                      onPressed: () => Navigator.pop(context, _center),
                      child: const Text('Bu konumu kullan'),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
