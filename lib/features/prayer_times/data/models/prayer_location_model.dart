import '../../domain/entities/location_mode.dart';
import '../../domain/entities/prayer_location.dart';

class PrayerLocationModel extends PrayerLocation {
  const PrayerLocationModel({
    required super.mode,
    required super.latitude,
    required super.longitude,
    super.city,
    super.country,
    super.timezone,
  });

  factory PrayerLocationModel.fromEntity(PrayerLocation location) => PrayerLocationModel(
        mode: location.mode,
        latitude: location.latitude,
        longitude: location.longitude,
        city: location.city,
        country: location.country,
        timezone: location.timezone,
      );

  factory PrayerLocationModel.fromJson(Map<String, dynamic> json) => PrayerLocationModel(
        mode: json['mode'] == 'manual' ? LocationMode.manual : LocationMode.gps,
        latitude: (json['latitude'] as num).toDouble(),
        longitude: (json['longitude'] as num).toDouble(),
        city: json['city'] as String?,
        country: json['country'] as String?,
        timezone: json['timezone'] as String? ?? 'UTC',
      );

  Map<String, dynamic> toJson() => {
        'mode': mode.name,
        'latitude': latitude,
        'longitude': longitude,
        'city': city,
        'country': country,
        'timezone': timezone,
      };
}
