import 'package:equatable/equatable.dart';

/// Persisted state of the Tasbih (dhikr) counter.
class TasbihSession extends Equatable {
  final String dhikrText;
  final int count;
  final int target;

  const TasbihSession({this.dhikrText = 'SubhanAllah', this.count = 0, this.target = 33});

  TasbihSession copyWith({String? dhikrText, int? count, int? target}) => TasbihSession(
        dhikrText: dhikrText ?? this.dhikrText,
        count: count ?? this.count,
        target: target ?? this.target,
      );

  @override
  List<Object?> get props => [dhikrText, count, target];
}
