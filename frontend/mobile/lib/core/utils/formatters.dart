import 'package:intl/intl.dart';

String formatDistance(double meters) {
  if (meters < 950) return '${(meters / 10).round() * 10} m';
  return '${NumberFormat(meters < 10000 ? '0.0' : '0', 'tr_TR').format(meters / 1000)} km';
}

String formatRating(double value) => NumberFormat('0.0', 'tr_TR').format(value);

String formatDate(DateTime date) => DateFormat('d MMMM y', 'tr_TR').format(date.toLocal());

String formatRelativeDate(DateTime date, {DateTime? now}) {
  final days = (now ?? DateTime.now()).difference(date).inDays;
  if (days < 1) return 'Bugün';
  if (days == 1) return 'Dün';
  if (days < 7) return '$days gün önce';
  if (days < 30) return '${days ~/ 7} hafta önce';
  if (days < 365) return '${days ~/ 30} ay önce';
  return formatDate(date);
}

String? formatPriceRange(num? from, num? to) {
  if (from == null) return null;
  final money = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0, customPattern: '#,##0 ¤');
  if (to == null) return money.format(from);
  return '${NumberFormat('#,##0', 'tr_TR').format(from)} – ${money.format(to)}';
}

/// Arama için Türkçe karakterleri sadeleştirir. Sunucudaki `private.tr_normalize` ile aynıdır.
String normalizeTr(String input) {
  const map = {
    'İ': 'i', 'I': 'i', 'ı': 'i', 'Ş': 's', 'ş': 's', 'Ğ': 'g', 'ğ': 'g', 'Ü': 'u', 'ü': 'u', //
    'Ö': 'o', 'ö': 'o', 'Ç': 'c', 'ç': 'c', 'Â': 'a', 'â': 'a', 'Î': 'i', 'î': 'i', 'Û': 'u', 'û': 'u',
  };
  return input.split('').map((c) => map[c] ?? c).join().toLowerCase().trim();
}

/// "Bayburt" -> "Bayburtlu". Ünlü uyumuna göre -lı/-li/-lu/-lü ekler.
String hometownAdjective(String city) {
  final lower = city.replaceAll('I', 'ı').replaceAll('İ', 'i').toLowerCase();
  for (final c in lower.split('').reversed) {
    if ('aıâ'.contains(c)) return '${city}lı';
    if ('eiî'.contains(c)) return '${city}li';
    if ('ouû'.contains(c)) return '${city}lu';
    if ('öü'.contains(c)) return '${city}lü';
  }
  return '${city}lı';
}
