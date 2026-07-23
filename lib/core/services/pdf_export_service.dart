import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../features/prayer_times/domain/entities/prayer_timings.dart';

/// Builds and shares/prints a monthly prayer-timetable PDF, using
/// `printing`'s share sheet (which layers on top of `share_plus`).
class PdfExportService {
  const PdfExportService();

  Future<Uint8List> buildMonthlyCalendarPdf({
    required List<PrayerTimings> timings,
    required String monthLabel,
    required String locationLabel,
  }) async {
    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(level: 0, text: 'Prayer Times — $monthLabel'),
          pw.Text(locationLabel, style: const pw.TextStyle(fontSize: 12)),
          pw.SizedBox(height: 12),
          pw.Table.fromTextArray(
            headers: ['Date', 'Fajr', 'Sunrise', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'],
            data: [
              for (final day in timings)
                [
                  DateFormat('d MMM').format(day.date),
                  DateFormat.Hm().format(day.fajr),
                  DateFormat.Hm().format(day.sunrise),
                  DateFormat.Hm().format(day.dhuhr),
                  DateFormat.Hm().format(day.asr),
                  DateFormat.Hm().format(day.maghrib),
                  DateFormat.Hm().format(day.isha),
                ],
            ],
            cellAlignment: pw.Alignment.center,
            headerAlignment: pw.Alignment.center,
          ),
        ],
      ),
    );

    return doc.save();
  }

  /// Shares the generated PDF via the platform share sheet.
  Future<void> shareMonthlyCalendar({
    required List<PrayerTimings> timings,
    required String monthLabel,
    required String locationLabel,
  }) async {
    final bytes = await buildMonthlyCalendarPdf(timings: timings, monthLabel: monthLabel, locationLabel: locationLabel);
    await Printing.sharePdf(bytes: bytes, filename: 'prayer-times-$monthLabel.pdf');
  }

  /// Opens the native print dialog for the generated PDF.
  Future<void> printMonthlyCalendar({
    required List<PrayerTimings> timings,
    required String monthLabel,
    required String locationLabel,
  }) async {
    final bytes = await buildMonthlyCalendarPdf(timings: timings, monthLabel: monthLabel, locationLabel: locationLabel);
    await Printing.layoutPdf(onLayout: (_) async => bytes);
  }
}
