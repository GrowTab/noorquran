import 'package:equatable/equatable.dart';

/// A worked example of how 2-3 separate Arabic letters visually connect
/// into a single joined form. Backs Module 4 (Joining Letters).
class LetterJoiningExample extends Equatable {
  final String id;
  final List<String> letters;
  final String joinedForm;
  final String explanation;

  const LetterJoiningExample({
    required this.id,
    required this.letters,
    required this.joinedForm,
    required this.explanation,
  });

  @override
  List<Object?> get props => [id, letters, joinedForm, explanation];
}
