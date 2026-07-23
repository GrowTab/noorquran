import 'package:equatable/equatable.dart';

/// Compass bearing (degrees from true North) to the Kaaba, plus the
/// great-circle distance to it, for a given location.
class QiblaDirection extends Equatable {
  final double bearingDegrees;
  final double distanceKm;

  const QiblaDirection({required this.bearingDegrees, required this.distanceKm});

  @override
  List<Object?> get props => [bearingDegrees, distanceKm];
}
