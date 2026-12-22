// Unit tests for the "Open now / Closed" badge logic.
// Run with:  flutter test test/opening_status_test.dart

import 'package:abc_travels/core/opening_status.dart';
import 'package:abc_travels/models/destination.dart';
import 'package:flutter_test/flutter_test.dart';

/// Builds a test destination with only the fields the badge needs.
Destination place({
  int? open,
  int? close,
  int? closeWeekend,
  bool allDay = false,
  double fee = 0,
}) =>
    Destination(
      id: 'test',
      name: 'Test place',
      district: 'Colombo',
      category: 'Heritage',
      description: '',
      entryFeeLkr: fee,
      openingHours: '',
      openMin: open,
      closeMin: close,
      closeMinWeekend: closeWeekend,
      openAllDay: allDay,
      imageUrl: '',
      lat: 0,
      lng: 0,
    );

void main() {
  // 7 December 2026 is a Monday, 12 December 2026 is a Saturday.
  DateTime monday(int h, [int m = 0]) => DateTime(2026, 12, 7, h, m);
  DateTime saturday(int h, [int m = 0]) => DateTime(2026, 12, 12, h, m);

  final ccfSite = place(open: 7 * 60, close: 17 * 60); // 7:00 AM - 5:00 PM

  group('openStatusFor', () {
    test('open in the middle of the day', () {
      final s = openStatusFor(ccfSite, now: monday(10))!;
      expect(s.state, OpenState.open);
      expect(s.label, 'Open now · until 5:00 PM');
    });

    test('closing soon within the last hour', () {
      final s = openStatusFor(ccfSite, now: monday(16, 15))!;
      expect(s.state, OpenState.closingSoon);
      expect(s.label, 'Closes soon · 5:00 PM');
    });

    test('closed before opening time', () {
      final s = openStatusFor(ccfSite, now: monday(6, 30))!;
      expect(s.state, OpenState.closed);
      expect(s.label, 'Closed · opens 7:00 AM');
    });

    test('closed exactly at closing time', () {
      final s = openStatusFor(ccfSite, now: monday(17))!;
      expect(s.state, OpenState.closed);
      expect(s.label, 'Closed · opens 7:00 AM tomorrow');
    });

    test('weekend closing time is used on Saturday', () {
      // Lotus Tower style: 9 AM - 10 PM, until 11 PM on weekends.
      final tower = place(open: 9 * 60, close: 22 * 60, closeWeekend: 23 * 60);
      expect(openStatusFor(tower, now: monday(22, 30))!.state,
          OpenState.closed);
      expect(openStatusFor(tower, now: saturday(22, 30))!.state,
          OpenState.closingSoon);
    });

    test('public places are always open', () {
      final beach = place(allDay: true);
      expect(openStatusFor(beach, now: monday(3))!.state, OpenState.allDay);
    });

    test('no badge when there are no structured hours', () {
      expect(openStatusFor(place(), now: monday(10)), isNull);
    });
  });

  group('formatMinutes', () {
    test('formats morning, noon, evening and midnight', () {
      expect(formatMinutes(330), '5:30 AM');
      expect(formatMinutes(720), '12:00 PM');
      expect(formatMinutes(1380), '11:00 PM');
      expect(formatMinutes(0), '12:00 AM');
    });
  });

  test('isFree is true only when the entry fee is zero', () {
    expect(place(fee: 0).isFree, isTrue);
    expect(place(fee: 500).isFree, isFalse);
  });
}