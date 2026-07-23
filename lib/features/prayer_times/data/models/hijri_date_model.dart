import '../../domain/entities/hijri_date.dart';

class HijriDateModel extends HijriDate {
  const HijriDateModel({
    required super.day,
    required super.month,
    required super.monthNameEn,
    required super.monthNameAr,
    required super.year,
    required super.weekdayEn,
    super.holidays,
  });

  /// Parses the `date.hijri` object from an AlAdhan `/timings` response.
  factory HijriDateModel.fromAlAdhanJson(Map<String, dynamic> json) {
    final monthJson = json['month'] as Map<String, dynamic>;
    final weekdayJson = json['weekday'] as Map<String, dynamic>?;
    return HijriDateModel(
      day: int.parse(json['day'] as String),
      month: (monthJson['number'] as num).toInt(),
      monthNameEn: monthJson['en'] as String? ?? '',
      monthNameAr: monthJson['ar'] as String? ?? '',
      year: int.parse(json['year'] as String),
      weekdayEn: weekdayJson?['en'] as String? ?? '',
      holidays: (json['holidays'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
    );
  }

  factory HijriDateModel.fromJson(Map<String, dynamic> json) => HijriDateModel(
        day: json['day'] as int,
        month: json['month'] as int,
        monthNameEn: json['monthNameEn'] as String,
        monthNameAr: json['monthNameAr'] as String,
        year: json['year'] as int,
        weekdayEn: json['weekdayEn'] as String,
        holidays: (json['holidays'] as List<dynamic>?)?.map((e) => e as String).toList() ?? const [],
      );

  Map<String, dynamic> toJson() => {
        'day': day,
        'month': month,
        'monthNameEn': monthNameEn,
        'monthNameAr': monthNameAr,
        'year': year,
        'weekdayEn': weekdayEn,
        'holidays': holidays,
      };
}
