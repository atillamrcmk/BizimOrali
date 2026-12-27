import 'package:bizim_orali/features/business/data/business_dto.dart';
import 'package:bizim_orali/features/business/domain/business.dart';
import 'package:bizim_orali/features/business/domain/opening_hours.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // 2026-12-28 Pazartesi
  DateTime at(int day, int hour, [int minute = 0]) => DateTime(2026, 12, 27 + day, hour, minute);
  const hours = [
    WorkingDay(dayOfWeek: 1, openTime: '09:00', closeTime: '19:00'),
    WorkingDay(dayOfWeek: 2, openTime: '18:00', closeTime: '02:00'),
    WorkingDay(dayOfWeek: 3, isClosed: true),
    WorkingDay(dayOfWeek: 4, isOpen24Hours: true),
  ];

  test('saat yoksa açık/kapalı iddiası yapılmaz', () => expect(isOpenAt(const [], at(1, 12)), isNull));
  test('açılış dahil, kapanış hariç', () {
    expect(isOpenAt(hours, at(1, 8, 59)), isFalse);
    expect(isOpenAt(hours, at(1, 9)), isTrue);
    expect(isOpenAt(hours, at(1, 19)), isFalse);
  });
  test('gece yarısını aşan mesai ertesi güne taşar', () {
    expect(isOpenAt(hours, at(2, 23)), isTrue);
    expect(isOpenAt(hours, at(3, 1, 30)), isTrue); // Çarşamba kapalı ama Salı mesaisi sürüyor
    expect(isOpenAt(hours, at(3, 2)), isFalse);
  });
  test('24 saat açık gün', () => expect(isOpenAt(hours, at(4, 4)), isTrue));

  test('kapalı ve 24 saat açık günlerin saati sunucuya gönderilmez', () {
    for (final day in const [
      WorkingDay(dayOfWeek: 7, openTime: '09:00', closeTime: '19:00', isClosed: true),
      WorkingDay(dayOfWeek: 7, openTime: '09:00', closeTime: '19:00', isOpen24Hours: true),
    ]) {
      final json = WorkingDayDto.fromEntity(day).toJson();
      expect(json['open_time'], isNull);
      expect(json['close_time'], isNull);
    }
  });
}
