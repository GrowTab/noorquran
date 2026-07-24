import 'package:equatable/equatable.dart';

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
