import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/location_service.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/utils/geo.dart';
import '../../../shared/widgets/feedback.dart';
import '../../business/domain/business.dart';
import '../domain/map_service.dart';
import 'map_providers.dart';

/// Konum ve şehir bilinmiyorken açılan yer: İstanbul.
const defaultCenter = GeoPoint(41.03, 28.9);

List<BusinessMapMarker> markersOf(List<BusinessSummary> businesses) => [
  for (final b in businesses)
    BusinessMapMarker(
      id: b.id,
      position: b.location,
      label: b.reviewCount == 0 ? 'Yeni' : formatRating(b.averageRating),
    ),
];

/// İşletme listesini haritada gösteren hazır bileşen (arama ve detay ekranı).
class BusinessMap extends ConsumerWidget {
  const BusinessMap({
    super.key,
    required this.businesses,
    this.selectedId,
    this.onSelected,
    this.fitToBusinesses = false,
  });
  final List<BusinessSummary> businesses;
  final String? selectedId;
  final ValueChanged<BusinessSummary>? onSelected;
  final bool fitToBusinesses;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final service = ref.watch(mapServiceProvider);
    if (!service.isAvailable) {
      return const StateMessage(
        icon: Icons.map_outlined,
        title: 'Harita kullanılamıyor',
        message: 'Liste görünümünü ve yol tarifini kullanmaya devam edebilirsin.',
      );
    }
    return service.build(
      MapViewOptions(
        center: businesses.firstOrNull?.location ?? defaultCenter,
        zoom: businesses.length == 1 ? 14 : 10,
        markers: markersOf(businesses),
        selectedId: selectedId,
        userLocation: ref.watch(currentLocationProvider),
        onReady: fitToBusinesses ? (map) => map.fit([for (final b in businesses) b.location]) : null,
        onMarkerTap: (id) {
          final match = businesses.where((b) => b.id == id).firstOrNull;
          if (match != null) onSelected?.call(match);
        },
      ),
    );
  }
}
