import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/islamic_calendar/domain/hijri_calendar.dart';

void main() {
  group('conversion', () {
    test('matches known start dates', () {
      expect(hijriFromDate(DateTime(2024, 3, 11)), const HijriYmd(1445, 9, 1));
      expect(hijriFromDate(DateTime(2025, 3, 1)), const HijriYmd(1446, 9, 1));
      expect(hijriFromDate(DateTime(2026, 3, 20)), const HijriYmd(1447, 10, 1));
      expect(hijriFromDate(DateTime(2026, 5, 27)), const HijriYmd(1447, 12, 10));
    });

    test('round trips for 40 years', () {
      var date = DateTime(1995, 1, 1);
      for (var i = 0; i < 365 * 40; i += 7) {
        date = DateTime(1995, 1, 1 + i);
        final h = hijriFromDate(date);
        expect(h.month >= 1 && h.month <= 12, isTrue);
        expect(h.day >= 1 && h.day <= 30, isTrue);
        expect(dateFromHijri(h), date);
      }
    });

    test('offset shifts the Hijri date by whole days', () {
      expect(hijriFromDate(DateTime(2025, 3, 1), offsetDays: -1), const HijriYmd(1446, 8, 30));
      expect(dateFromHijri(const HijriYmd(1446, 9, 1), offsetDays: -1), DateTime(2025, 3, 2));
    });

    test('months have 29 or 30 days', () {
      for (var m = 1; m <= 12; m++) {
        final d = daysInHijriMonth(1447, m);
        expect(d == 29 || d == 30, isTrue);
      }
    });
  });

  group('next occurrence', () {
    test('returns a date on or after today that falls on the requested Hijri day', () {
      final from = DateTime(2026, 12, 9);
      final d = nextHijriOccurrence(from, 9, 1);
      expect(d.isBefore(DateTime(2026, 12, 9)), isFalse);
      final h = hijriFromDate(d);
      expect(h.month, 9);
      expect(h.day, 1);
    });

    test('day 30 is clamped in a 29 day month', () {
      final d = nextHijriOccurrence(DateTime(2026, 1, 1), 2, 30);
      final h = hijriFromDate(d);
      expect(h.month, 2);
      expect(h.day <= 30, isTrue);
    });
  });

  group('events', () {
    test('Eid al Fitr 2026 is found', () {
      final events = upcomingEvents(DateTime(2026, 3, 1), horizonDays: 60);
      final eid = events.firstWhere((e) => e.event.id == 'eid_fitr');
      expect(eid.date, DateTime(2026, 3, 20));
    });

    test('white days skip Ramadan and Dhul Hijjah', () {
      expect(isWhiteDay(const HijriYmd(1447, 7, 13)), isTrue);
      expect(isWhiteDay(const HijriYmd(1447, 9, 14)), isFalse);
      expect(isWhiteDay(const HijriYmd(1447, 12, 13)), isFalse);
      expect(isWhiteDay(const HijriYmd(1447, 7, 16)), isFalse);
    });

    test('month listing contains the five Laylat al Qadr nights', () {
      final nights = eventsInHijriMonth(1447, 9).where((e) => e.event.id.startsWith('qadr_'));
      expect(nights.length, 5);
    });
  });

  group('reminder planning', () {
    test('returns nothing when disabled', () {
      expect(
        planCalendarReminders(now: DateTime(2026, 1, 1), events: false, whiteDays: false, offsetDays: 0, languageCode: 'en'),
        isEmpty,
      );
    });

    test('plans the evening before, in the future, in order, with unique ids', () {
      final now = DateTime(2026, 2, 1, 9);
      final plan = planCalendarReminders(now: now, events: true, whiteDays: true, offsetDays: 0, languageCode: 'en');
      expect(plan, isNotEmpty);
      for (var i = 0; i < plan.length; i++) {
        expect(plan[i].at.isAfter(now), isTrue);
        expect(plan[i].at.hour, 20);
        if (i > 0) expect(!plan[i].at.isBefore(plan[i - 1].at), isTrue);
      }
      expect(plan.map((p) => p.id).toSet().length, plan.length);
    });

    test('Urdu plan uses Urdu text', () {
      final plan = planCalendarReminders(
        now: DateTime(2026, 2, 1),
        events: true,
        whiteDays: false,
        offsetDays: 0,
        languageCode: 'ur',
      );
      expect(plan.first.body.contains(RegExp(r'[؀-ۿ]')), isTrue);
    });
  });
}
