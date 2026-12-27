import 'business.dart';

const dayNames = ['Pazartesi', 'Salı', 'Çarşamba', 'Perşembe', 'Cuma', 'Cumartesi', 'Pazar'];

int _minutes(String time) {
  final p = time.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

/// Sunucudaki `private.is_business_open` ile aynı kural. [istanbulTime] İstanbul yerel saatidir.
bool? isOpenAt(List<WorkingDay> hours, DateTime istanbulTime) {
  if (hours.isEmpty) return null;
  final now = istanbulTime.hour * 60 + istanbulTime.minute;
  final yesterday = istanbulTime.weekday == 1 ? 7 : istanbulTime.weekday - 1;
  for (final h in hours) {
    if (h.isClosed) continue;
    if (h.isOpen24Hours) {
      if (h.dayOfWeek == istanbulTime.weekday) return true;
      continue;
    }
    final open = _minutes(h.openTime!), close = _minutes(h.closeTime!);
    final overnight = close < open;
    if (h.dayOfWeek == istanbulTime.weekday && now >= open && (overnight || now < close)) return true;
    if (h.dayOfWeek == yesterday && overnight && now < close) return true;
  }
  return false;
}

/// Türkiye 2016'dan beri yaz saati uygulamıyor: her zaman UTC+3.
DateTime istanbulNow() => DateTime.now().toUtc().add(const Duration(hours: 3));

String describeDay(WorkingDay day) => day.isClosed
    ? 'Kapalı'
    : day.isOpen24Hours
    ? '24 saat açık'
    : '${day.openTime} – ${day.closeTime}';
