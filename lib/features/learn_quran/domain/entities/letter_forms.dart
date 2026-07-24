import 'package:equatable/equatable.dart';

class LetterForms extends Equatable {
  final String isolated;
  final String beginning;
  final String middle;
  final String end;

  const LetterForms({
    required this.isolated,
    required this.beginning,
    required this.middle,
    required this.end,
  });

  @override
  List<Object?> get props => [isolated, beginning, middle, end];
}
