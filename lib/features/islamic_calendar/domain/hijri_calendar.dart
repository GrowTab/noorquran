/// Offline Hijri calendar (tabular Islamic civil calendar) plus the main
/// Islamic events and reminder planning.
///
/// The tabular calendar can differ by one day from the day the moon is
/// actually sighted in a given country, so every function takes an
/// `offsetDays` adjustment (-1, 0 or +1) the user can set.
library;

class HijriYmd {
  final int year;
  final int month;
  final int day;

  const HijriYmd(this.year, this.month, this.day);

  @override
  bool operator ==(Object other) =>
      other is HijriYmd && other.year == year && other.month == month && other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '$day/$month/$year';
}

const List<String> hijriMonthNamesEn = [
  'Muharram',
  'Safar',
  'Rabi al Awwal',
  'Rabi al Thani',
  'Jumada al Awwal',
  'Jumada al Thani',
  'Rajab',
  'Shaban',
  'Ramadan',
  'Shawwal',
  'Dhul Qadah',
  'Dhul Hijjah',
];

const List<String> hijriMonthNamesUr = [
  'محرم',
  'صفر',
  'ربیع الاول',
  'ربیع الثانی',
  'جمادی الاول',
  'جمادی الثانی',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذوالقعدہ',
  'ذوالحجہ',
];

int gregorianToJdn(int year, int month, int day) {
  final a = (14 - month) ~/ 12;
  final y = year + 4800 - a;
  final m = month + 12 * a - 3;
  return day + (153 * m + 2) ~/ 5 + 365 * y + y ~/ 4 - y ~/ 100 + y ~/ 400 - 32045;
}

int dateToJdn(DateTime date) => gregorianToJdn(date.year, date.month, date.day);

/// Local calendar date (midnight) of a Julian day number.
DateTime jdnToDate(int jdn) {
  final utc = DateTime.utc(1970, 1, 1).add(Duration(days: jdn - 2440588));
  return DateTime(utc.year, utc.month, utc.day);
}

HijriYmd jdnToHijri(int jdn) {
  var l = jdn - 1948440 + 10632;
  final n = (l - 1) ~/ 10631;
  l = l - 10631 * n + 354;
  final j = ((10985 - l) ~/ 5316) * ((50 * l) ~/ 17719) + (l ~/ 5670) * ((43 * l) ~/ 15238);
  l = l - ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) - (j ~/ 16) * ((15238 * j) ~/ 43) + 29;
  final month = (24 * l) ~/ 709;
  final day = l - (709 * month) ~/ 24;
  final year = 30 * n + j - 30;
  return HijriYmd(year, month, day);
}

int hijriToJdn(int year, int month, int day) =>
    day + (59 * (month - 1) + 1) ~/ 2 + (year - 1) * 354 + (3 + 11 * year) ~/ 30 + 1948440 - 1;

HijriYmd hijriFromDate(DateTime date, {int offsetDays = 0}) => jdnToHijri(dateToJdn(date) + offsetDays);

DateTime dateFromHijri(HijriYmd h, {int offsetDays = 0}) => jdnToDate(hijriToJdn(h.year, h.month, h.day) - offsetDays);

int daysInHijriMonth(int year, int month) {
  final nextYear = month == 12 ? year + 1 : year;
  final nextMonth = month == 12 ? 1 : month + 1;
  return hijriToJdn(nextYear, nextMonth, 1) - hijriToJdn(year, month, 1);
}

/// Next Gregorian date (today or later) on which the Hijri [month]/[day]
/// falls. A day beyond the length of that month is clamped to its last day.
DateTime nextHijriOccurrence(DateTime from, int month, int day, {int offsetDays = 0}) {
  final today = DateTime(from.year, from.month, from.day);
  final currentYear = hijriFromDate(today, offsetDays: offsetDays).year;
  for (var year = currentYear; year <= currentYear + 2; year++) {
    final d = day > daysInHijriMonth(year, month) ? daysInHijriMonth(year, month) : day;
    final date = dateFromHijri(HijriYmd(year, month, d), offsetDays: offsetDays);
    if (!date.isBefore(today)) return date;
  }
  return today;
}

// ---------------------------------------------------------------------------
// Events
// ---------------------------------------------------------------------------

enum IslamicEventKind { eid, fasting, night, other }

class IslamicEvent {
  final String id;
  final int month;
  final int day;
  final String titleEn;
  final String titleUr;
  final IslamicEventKind kind;

  const IslamicEvent({
    required this.id,
    required this.month,
    required this.day,
    required this.titleEn,
    required this.titleUr,
    required this.kind,
  });

  String title(String languageCode) => languageCode == 'ur' ? titleUr : titleEn;
}

const List<IslamicEvent> kIslamicEvents = [
  IslamicEvent(
      id: 'new_year', month: 1, day: 1, titleEn: 'Islamic New Year', titleUr: 'اسلامی نیا سال', kind: IslamicEventKind.other),
  IslamicEvent(id: 'ashura', month: 1, day: 10, titleEn: 'Day of Ashura', titleUr: 'یومِ عاشورہ', kind: IslamicEventKind.fasting),
  IslamicEvent(
      id: 'mawlid', month: 3, day: 12, titleEn: 'Mawlid an Nabi', titleUr: 'میلادالنبی ﷺ', kind: IslamicEventKind.other),
  IslamicEvent(
      id: 'isra_miraj', month: 7, day: 27, titleEn: 'Isra and Miraj', titleUr: 'شبِ معراج', kind: IslamicEventKind.night),
  IslamicEvent(
      id: 'shab_e_barat', month: 8, day: 15, titleEn: 'Mid Shaban (Shab e Barat)', titleUr: 'شبِ برات', kind: IslamicEventKind.night),
  IslamicEvent(
      id: 'ramadan_start',
      month: 9,
      day: 1,
      titleEn: 'First day of Ramadan',
      titleUr: 'رمضان المبارک کا پہلا دن',
      kind: IslamicEventKind.other),
  IslamicEvent(
      id: 'qadr_21', month: 9, day: 21, titleEn: 'Laylat al Qadr (21st night)', titleUr: 'شبِ قدر (اکیسویں رات)', kind: IslamicEventKind.night),
  IslamicEvent(
      id: 'qadr_23', month: 9, day: 23, titleEn: 'Laylat al Qadr (23rd night)', titleUr: 'شبِ قدر (تیئسویں رات)', kind: IslamicEventKind.night),
  IslamicEvent(
      id: 'qadr_25', month: 9, day: 25, titleEn: 'Laylat al Qadr (25th night)', titleUr: 'شبِ قدر (پچیسویں رات)', kind: IslamicEventKind.night),
  IslamicEvent(
      id: 'qadr_27', month: 9, day: 27, titleEn: 'Laylat al Qadr (27th night)', titleUr: 'شبِ قدر (ستائیسویں رات)', kind: IslamicEventKind.night),
  IslamicEvent(
      id: 'qadr_29', month: 9, day: 29, titleEn: 'Laylat al Qadr (29th night)', titleUr: 'شبِ قدر (انتیسویں رات)', kind: IslamicEventKind.night),
  IslamicEvent(id: 'eid_fitr', month: 10, day: 1, titleEn: 'Eid al Fitr', titleUr: 'عیدالفطر', kind: IslamicEventKind.eid),
  IslamicEvent(id: 'arafah', month: 12, day: 9, titleEn: 'Day of Arafah', titleUr: 'یومِ عرفہ', kind: IslamicEventKind.fasting),
  IslamicEvent(id: 'eid_adha', month: 12, day: 10, titleEn: 'Eid al Adha', titleUr: 'عیدالاضحیٰ', kind: IslamicEventKind.eid),
];

/// White days (Ayyam al Bid): the 13th, 14th and 15th of each month are days
/// of recommended fasting, except in Ramadan (fasting is obligatory) and in
/// Dhul Hijjah (the 13th is a day of Tashreeq when fasting is not allowed).
bool isWhiteDay(HijriYmd h) => h.day >= 13 && h.day <= 15 && h.month != 9 && h.month != 12;

class EventOccurrence {
  final IslamicEvent event;
  final DateTime date;

  const EventOccurrence(this.event, this.date);
}

Map<int, List<IslamicEvent>> _eventsByMonthDay() {
  final map = <int, List<IslamicEvent>>{};
  for (final e in kIslamicEvents) {
    map.putIfAbsent(e.month * 100 + e.day, () => []).add(e);
  }
  return map;
}

final Map<int, List<IslamicEvent>> _byMonthDay = _eventsByMonthDay();

List<IslamicEvent> eventsOnHijriDay(HijriYmd h) => _byMonthDay[h.month * 100 + h.day] ?? const [];

/// Events falling in the given Hijri month, in date order.
List<EventOccurrence> eventsInHijriMonth(int year, int month, {int offsetDays = 0}) {
  final result = <EventOccurrence>[];
  for (var day = 1; day <= daysInHijriMonth(year, month); day++) {
    final h = HijriYmd(year, month, day);
    for (final e in eventsOnHijriDay(h)) {
      result.add(EventOccurrence(e, dateFromHijri(h, offsetDays: offsetDays)));
    }
  }
  return result;
}

/// Next events from [from] (inclusive) within [horizonDays].
List<EventOccurrence> upcomingEvents(DateTime from, {int horizonDays = 400, int offsetDays = 0}) {
  final start = DateTime(from.year, from.month, from.day);
  final result = <EventOccurrence>[];
  for (var i = 0; i < horizonDays; i++) {
    final date = DateTime(start.year, start.month, start.day + i);
    final h = hijriFromDate(date, offsetDays: offsetDays);
    for (final e in eventsOnHijriDay(h)) {
      result.add(EventOccurrence(e, date));
    }
  }
  return result;
}

// ---------------------------------------------------------------------------
// Reminder planning
// ---------------------------------------------------------------------------

class PlannedReminder {
  final int id;
  final DateTime at;
  final String title;
  final String body;

  const PlannedReminder({required this.id, required this.at, required this.title, required this.body});
}

const int kEventReminderIdBase = 7100;

/// Plans evening reminders (at 8 pm, the day before) for Islamic events and
/// white days, for the next [horizonDays]. Only future reminders are returned,
/// at most [maxCount], soonest first.
List<PlannedReminder> planCalendarReminders({
  required DateTime now,
  required bool events,
  required bool whiteDays,
  required int offsetDays,
  required String languageCode,
  int horizonDays = 150,
  int maxCount = 40,
}) {
  if (!events && !whiteDays) return const [];
  final ur = languageCode == 'ur';
  final planned = <PlannedReminder>[];
  final today = DateTime(now.year, now.month, now.day);

  for (var i = 0; i <= horizonDays; i++) {
    final date = DateTime(today.year, today.month, today.day + i);
    final reminderAt = DateTime(date.year, date.month, date.day - 1, 20);
    if (!reminderAt.isAfter(now)) continue;
    final h = hijriFromDate(date, offsetDays: offsetDays);

    if (events) {
      for (final e in eventsOnHijriDay(h)) {
        final title = e.title(languageCode);
        final String body;
        if (e.kind == IslamicEventKind.night) {
          body = ur ? 'آج مغرب کے بعد $title شروع ہو رہی ہے۔' : 'After Maghrib tonight begins: $title.';
        } else if (e.kind == IslamicEventKind.eid || e.id == 'ramadan_start') {
          body = ur
              ? 'کل $title متوقع ہے (چاند نظر آنے سے مشروط)۔'
              : 'Tomorrow is expected to be $title (subject to moon sighting).';
        } else {
          body = ur ? 'کل $title ہے۔' : 'Tomorrow is $title.';
        }
        planned.add(PlannedReminder(id: 0, at: reminderAt, title: title, body: body));
      }
    }

    if (whiteDays && h.day == 13 && isWhiteDay(h)) {
      planned.add(PlannedReminder(
        id: 0,
        at: reminderAt,
        title: ur ? 'ایامِ بیض' : 'White days (Ayyam al Bid)',
        body: ur
            ? 'کل سے ایامِ بیض شروع ہو رہے ہیں۔ تیرہ، چودہ اور پندرہ تاریخ کے روزے مستحب ہیں۔'
            : 'The white days begin tomorrow. Fasting on the 13th, 14th and 15th is recommended.',
      ));
    }
  }

  planned.sort((a, b) => a.at.compareTo(b.at));
  final limited = planned.take(maxCount).toList();
  return [
    for (var i = 0; i < limited.length; i++)
      PlannedReminder(id: kEventReminderIdBase + i, at: limited[i].at, title: limited[i].title, body: limited[i].body),
  ];
}
