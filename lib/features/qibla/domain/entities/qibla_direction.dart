import 'package:equatable/equatable.dart';

class QiblaDirection extends Equatable {
  final double bearingDegrees;
  final double distanceKm;

  const QiblaDirection({required this.bearingDegrees, required this.distanceKm});

  @override
  List<Object?> get props => [bearingDegrees, distanceKm];
}
