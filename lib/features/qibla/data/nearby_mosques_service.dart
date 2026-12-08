import 'dart:math' as math;

import 'package:dio/dio.dart';

class Mosque {
  final String name;
  final double latitude;
  final double longitude;
  final double distanceMeters;

  /// Compass bearing from the user to the mosque, 0 to 360.
  final double bearingDegrees;

  const Mosque({
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
    required this.bearingDegrees,
  });
}

double haversineMeters(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371000.0;
  final dLat = _rad(lat2 - lat1);
  final dLon = _rad(lon2 - lon1);
  final a = math.pow(math.sin(dLat / 2), 2) +
      math.cos(_rad(lat1)) * math.cos(_rad(lat2)) * math.pow(math.sin(dLon / 2), 2);
  return 2 * r * math.asin(math.min(1.0, math.sqrt(a)));
}

/// Initial great circle bearing from point 1 to point 2, in degrees 0 to 360.
double bearingDegrees(double lat1, double lon1, double lat2, double lon2) {
  final p1 = _rad(lat1), p2 = _rad(lat2);
  final dl = _rad(lon2 - lon1);
  final y = math.sin(dl) * math.cos(p2);
  final x = math.cos(p1) * math.sin(p2) - math.sin(p1) * math.cos(p2) * math.cos(dl);
  return (_deg(math.atan2(y, x)) + 360) % 360;
}

double _rad(double d) => d * math.pi / 180;
double _deg(double r) => r * 180 / math.pi;

/// Parses an Overpass API response into mosques sorted by distance.
List<Mosque> parseMosques(Map<String, dynamic> json, {required double lat, required double lon, String fallbackName = 'Mosque'}) {
  final elements = json['elements'];
  if (elements is! List) return const [];
  final seen = <String>{};
  final result = <Mosque>[];
  for (final e in elements) {
    if (e is! Map) continue;
    final center = e['center'];
    final eLat = (e['lat'] ?? (center is Map ? center['lat'] : null));
    final eLon = (e['lon'] ?? (center is Map ? center['lon'] : null));
    if (eLat is! num || eLon is! num) continue;
    final tags = e['tags'];
    final name = tags is Map ? (tags['name'] ?? tags['name:en'] ?? tags['name:ur'] ?? tags['name:ar']) : null;
    final displayName = name is String && name.trim().isNotEmpty ? name.trim() : fallbackName;
    final key = '${eLat.toStringAsFixed(4)},${eLon.toStringAsFixed(4)}';
    if (!seen.add(key)) continue;
    result.add(Mosque(
      name: displayName,
      latitude: eLat.toDouble(),
      longitude: eLon.toDouble(),
      distanceMeters: haversineMeters(lat, lon, eLat.toDouble(), eLon.toDouble()),
      bearingDegrees: bearingDegrees(lat, lon, eLat.toDouble(), eLon.toDouble()),
    ));
  }
  result.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
  return result;
}

/// Finds mosques near a point using OpenStreetMap data through the public
/// Overpass API (free, no key). Please keep requests light: one per screen open.
class NearbyMosquesService {
  final Dio _dio;

  NearbyMosquesService({Dio? dio})
      : _dio = dio ??
            Dio(BaseOptions(
              connectTimeout: const Duration(seconds: 12),
              receiveTimeout: const Duration(seconds: 25),
              headers: {'User-Agent': 'NoorAlQuranApp/1.0'},
            ));

  Future<List<Mosque>> find({required double lat, required double lon, int radiusMeters = 3000, int limit = 30}) async {
    final query = '[out:json][timeout:20];'
        '(node["amenity"="place_of_worship"]["religion"="muslim"](around:$radiusMeters,$lat,$lon);'
        'way["amenity"="place_of_worship"]["religion"="muslim"](around:$radiusMeters,$lat,$lon););'
        'out center 80;';
    final response = await _dio.post<Map<String, dynamic>>(
      'https://overpass-api.de/api/interpreter',
      data: 'data=${Uri.encodeQueryComponent(query)}',
      options: Options(contentType: Headers.formUrlEncodedContentType, responseType: ResponseType.json),
    );
    final data = response.data;
    if (data == null) return const [];
    return parseMosques(data, lat: lat, lon: lon).take(limit).toList();
  }
}
