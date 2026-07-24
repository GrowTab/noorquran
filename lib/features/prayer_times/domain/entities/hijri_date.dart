import 'package:equatable/equatable.dart';

class HijriDate extends Equatable {
  final int day;
  final int month;
  final String monthNameEn;
  final String monthNameAr;
  final int year;
  final String weekdayEn;
  final List<String> holidays;

  const HijriDate({
    required this.day,
    required this.month,
    required this.monthNameEn,
    required this.monthNameAr,
    required this.year,
    required this.weekdayEn,
    this.holidays = const [],
  });

  bool get isRamadan => month == 9;

  String get formatted => '$day $monthNameEn $year AH';

  @override
  List<Object?> get props => [day, month, monthNameEn, monthNameAr, year, weekdayEn, holidays];
}
