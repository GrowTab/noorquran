import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/qibla/data/nearby_mosques_service.dart';
import 'package:noor_quran/features/qibla/presentation/screens/ar_qibla_screen.dart';

void main() {
  test('signed angle wraps around north', () {
    expect(signedAngleDelta(350, 10), 20);
    expect(signedAngleDelta(10, 350), -20);
    expect(signedAngleDelta(90, 90), 0);
    expect(signedAngleDelta(0, 180).abs(), 180);
  });

  test('bearing from Lahore to the Kaaba points west south west', () {
    final b = bearingDegrees(31.5204, 74.3587, 21.4225, 39.8262);
    expect(b, inInclusiveRange(255, 265));
  });

  test('distance Lahore to Makkah is about 3600 km', () {
    final d = haversineMeters(31.5204, 74.3587, 21.4225, 39.8262) / 1000;
    expect(d, inInclusiveRange(3500, 3700));
  });

  test('overpass response is parsed, deduplicated and sorted', () {
    final json = {
      'elements': [
        {'type': 'node', 'lat': 31.5300, 'lon': 74.3600, 'tags': {'name': 'Far Masjid'}},
        {'type': 'way', 'center': {'lat': 31.5210, 'lon': 74.3590}, 'tags': {'name': 'Near Masjid'}},
        {'type': 'node', 'lat': 31.5210, 'lon': 74.3590, 'tags': {}},
        {'type': 'node'},
      ],
    };
    final list = parseMosques(json, lat: 31.5204, lon: 74.3587);
    expect(list.length, 2);
    expect(list.first.name, 'Near Masjid');
  });
}
