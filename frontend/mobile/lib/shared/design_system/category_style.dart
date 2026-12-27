import 'package:material_ui/material_ui.dart';

/// Kategori simgesi ve rengi. Anahtarlar veritabanından gelir; bilinmeyen anahtar "diğer" olur.
IconData categoryIcon(String key) => switch (key) {
  'car' => Icons.car_repair_rounded,
  'food' => Icons.restaurant_rounded,
  'electric' => Icons.bolt_rounded,
  'plumbing' => Icons.plumbing_rounded,
  'construction' => Icons.construction_rounded,
  'barber' => Icons.content_cut_rounded,
  'moving' => Icons.local_shipping_rounded,
  'realestate' => Icons.apartment_rounded,
  'market' => Icons.storefront_rounded,
  'furniture' => Icons.chair_rounded,
  'technology' => Icons.memory_rounded,
  'computer' => Icons.computer_rounded,
  'cleaning' => Icons.cleaning_services_rounded,
  'clothing' => Icons.checkroom_rounded,
  'jewelry' => Icons.diamond_rounded,
  'education' => Icons.school_rounded,
  'tourism' => Icons.luggage_rounded,
  'agriculture' => Icons.agriculture_rounded,
  'appliance' => Icons.local_laundry_service_rounded,
  _ => Icons.category_rounded,
};

({Color foreground, Color background}) categoryColors(BuildContext context, String key) {
  final dark = Theme.of(context).brightness == Brightness.dark;
  final base = switch (key) {
    'blue' => const Color(0xFF1F5F8B),
    'orange' => const Color(0xFFB4530A),
    'amber' => const Color(0xFF8F6400),
    'purple' => const Color(0xFF6B4A8E),
    _ => const Color(0xFF006B54),
  };
  return dark
      ? (
          foreground: Color.lerp(base, Colors.white, 0.55)!,
          background: Color.lerp(base, const Color(0xFF18211F), 0.72)!,
        )
      : (foreground: base, background: Color.lerp(base, Colors.white, 0.88)!);
}
