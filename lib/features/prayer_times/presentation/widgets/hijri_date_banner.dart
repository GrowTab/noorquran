import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/hijri_date.dart';

class HijriDateBanner extends StatelessWidget {
  final HijriDate hijriDate;
  final DateTime gregorianDate;

  const HijriDateBanner({super.key, required this.hijriDate, required this.gregorianDate});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(DateFormat.yMMMMd().format(gregorianDate), style: Theme.of(context).textTheme.bodyMedium),
        Text(hijriDate.formatted, style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
