import 'package:equatable/equatable.dart';

import 'location_mode.dart';

class PrayerLocation extends Equatable {
  final LocationMode mode;
  final double latitude;
  final double longitude;
  final String? city;
  final String? country;
  final String timezone;

  const PrayerLocation({
    required this.mode,
    required this.latitude,
    required this.longitude,
    this.city,
    this.country,
    this.timezone = 'UTC',
  });

  String get displayName {
    if (city != null && city!.isNotEmpty) {
      return country != null && country!.isNotEmpty ? '$city, $country' : city!;
    }
    return '${latitude.toStringAsFixed(3)}, ${longitude.toStringAsFixed(3)}';
  }

  PrayerLocation copyWith({
    LocationMode? mode,
    double? latitude,
    double? longitude,
    String? city,
    String? country,
    String? timezone,
  }) =>
      PrayerLocation(
        mode: mode ?? this.mode,
        latitude: latitude ?? this.latitude,
        longitude: longitude ?? this.longitude,
        city: city ?? this.city,
        country: country ?? this.country,
        timezone: timezone ?? this.timezone,
      );

  @override
  List<Object?> get props => [mode, latitude, longitude, city, country, timezone];
}
