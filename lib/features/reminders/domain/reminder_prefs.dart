class ReminderPrefs {
  final bool verseEnabled;
  final int hour;
  final int minute;
  final bool eventsEnabled;
  final bool whiteDaysEnabled;

  /// Moon sighting adjustment in days (-1, 0 or +1).
  final int hijriOffset;

  /// Friday: Surah Al Kahf reminder (morning) and Jumuah reminder.
  final bool kahfEnabled;
  final bool jumuahEnabled;
  final int jumuahHour;
  final int jumuahMinute;

  /// Yearly zakat reminder on a Hijri date.
  final bool zakatEnabled;
  final int zakatMonth;
  final int zakatDay;

  const ReminderPrefs({
    this.verseEnabled = false,
    this.hour = 8,
    this.minute = 0,
    this.eventsEnabled = false,
    this.whiteDaysEnabled = false,
    this.hijriOffset = 0,
    this.kahfEnabled = false,
    this.jumuahEnabled = false,
    this.jumuahHour = 11,
    this.jumuahMinute = 30,
    this.zakatEnabled = false,
    this.zakatMonth = 9,
    this.zakatDay = 1,
  });

  ReminderPrefs copyWith({
    bool? verseEnabled,
    int? hour,
    int? minute,
    bool? eventsEnabled,
    bool? whiteDaysEnabled,
    int? hijriOffset,
    bool? kahfEnabled,
    bool? jumuahEnabled,
    int? jumuahHour,
    int? jumuahMinute,
    bool? zakatEnabled,
    int? zakatMonth,
    int? zakatDay,
  }) => ReminderPrefs(
    verseEnabled: verseEnabled ?? this.verseEnabled,
    hour: hour ?? this.hour,
    minute: minute ?? this.minute,
    eventsEnabled: eventsEnabled ?? this.eventsEnabled,
    whiteDaysEnabled: whiteDaysEnabled ?? this.whiteDaysEnabled,
    hijriOffset: hijriOffset ?? this.hijriOffset,
    kahfEnabled: kahfEnabled ?? this.kahfEnabled,
    jumuahEnabled: jumuahEnabled ?? this.jumuahEnabled,
    jumuahHour: jumuahHour ?? this.jumuahHour,
    jumuahMinute: jumuahMinute ?? this.jumuahMinute,
    zakatEnabled: zakatEnabled ?? this.zakatEnabled,
    zakatMonth: zakatMonth ?? this.zakatMonth,
    zakatDay: zakatDay ?? this.zakatDay,
  );

  bool get anyEnabled =>
      verseEnabled || eventsEnabled || whiteDaysEnabled || kahfEnabled || jumuahEnabled || zakatEnabled;

  Map<String, dynamic> toMap() => {
    'verseEnabled': verseEnabled,
    'hour': hour,
    'minute': minute,
    'eventsEnabled': eventsEnabled,
    'whiteDaysEnabled': whiteDaysEnabled,
    'hijriOffset': hijriOffset,
    'kahfEnabled': kahfEnabled,
    'jumuahEnabled': jumuahEnabled,
    'jumuahHour': jumuahHour,
    'jumuahMinute': jumuahMinute,
    'zakatEnabled': zakatEnabled,
    'zakatMonth': zakatMonth,
    'zakatDay': zakatDay,
  };

  factory ReminderPrefs.fromMap(Map? map) {
    if (map == null) return const ReminderPrefs();
    int clamp(dynamic v, int min, int max, int fallback) => v is int ? v.clamp(min, max) : fallback;
    return ReminderPrefs(
      verseEnabled: map['verseEnabled'] == true,
      hour: clamp(map['hour'], 0, 23, 8),
      minute: clamp(map['minute'], 0, 59, 0),
      eventsEnabled: map['eventsEnabled'] == true,
      whiteDaysEnabled: map['whiteDaysEnabled'] == true,
      hijriOffset: clamp(map['hijriOffset'], -1, 1, 0),
      kahfEnabled: map['kahfEnabled'] == true,
      jumuahEnabled: map['jumuahEnabled'] == true,
      jumuahHour: clamp(map['jumuahHour'], 0, 23, 11),
      jumuahMinute: clamp(map['jumuahMinute'], 0, 59, 30),
      zakatEnabled: map['zakatEnabled'] == true,
      zakatMonth: clamp(map['zakatMonth'], 1, 12, 9),
      zakatDay: clamp(map['zakatDay'], 1, 30, 1),
    );
  }
}

/// Short, well known verses used for the daily reminder text. Only the
/// reference is shown so the notification works fully offline.
const List<({int surah, int ayah, String name})> kReminderVerses = [
  (surah: 1, ayah: 1, name: 'Al Fatihah'),
  (surah: 2, ayah: 255, name: 'Al Baqarah'),
  (surah: 2, ayah: 286, name: 'Al Baqarah'),
  (surah: 3, ayah: 8, name: 'Aal Imran'),
  (surah: 13, ayah: 28, name: 'Ar Rad'),
  (surah: 14, ayah: 7, name: 'Ibrahim'),
  (surah: 20, ayah: 114, name: 'Ta Ha'),
  (surah: 24, ayah: 35, name: 'An Nur'),
  (surah: 39, ayah: 53, name: 'Az Zumar'),
  (surah: 55, ayah: 13, name: 'Ar Rahman'),
  (surah: 59, ayah: 22, name: 'Al Hashr'),
  (surah: 65, ayah: 3, name: 'At Talaq'),
  (surah: 94, ayah: 5, name: 'Ash Sharh'),
  (surah: 112, ayah: 1, name: 'Al Ikhlas'),
];

({int surah, int ayah, String name}) reminderVerseFor(DateTime date) {
  final dayNumber = DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/ 86400000;
  return kReminderVerses[dayNumber % kReminderVerses.length];
}
