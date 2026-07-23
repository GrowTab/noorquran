import 'package:equatable/equatable.dart';

/// The four positional glyph shapes an Arabic letter can take depending on
/// where it sits in a word. Backs Module 2 (Letter Shapes) as well as the
/// static display in the Module 1 (Alphabet) lesson screen.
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
