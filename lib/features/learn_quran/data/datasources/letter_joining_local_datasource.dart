import '../../domain/entities/letter_joining_example.dart';

/// Static seed data for Module 4 (Joining Letters) — small set of common
/// letter-joining examples.
abstract class LetterJoiningLocalDataSource {
  List<LetterJoiningExample> getAllExamples();
}

class LetterJoiningLocalDataSourceImpl implements LetterJoiningLocalDataSource {
  const LetterJoiningLocalDataSourceImpl();

  @override
  List<LetterJoiningExample> getAllExamples() => _examples;

  static const List<LetterJoiningExample> _examples = [
    LetterJoiningExample(
      id: 'ba_ta',
      letters: ['ب', 'ت'],
      joinedForm: 'بت',
      explanation: 'Ba connects to Ta by using its "beginning" form, and Ta finishes the word in its "end" form.',
    ),
    LetterJoiningExample(
      id: 'lam_alif',
      letters: ['ل', 'ا'],
      joinedForm: 'لا',
      explanation: 'Lam and Alif combine into the special "Lam-Alif" ligature — a shape unique to this pair.',
    ),
    LetterJoiningExample(
      id: 'ain_lam_meem',
      letters: ['ع', 'ل', 'م'],
      joinedForm: 'علم',
      explanation: 'Ain (beginning), Lam (middle), and Meem (end) chain together to form "'
          'ilm" (knowledge).',
    ),
    LetterJoiningExample(
      id: 'kaf_taa_ba',
      letters: ['ك', 'ت', 'ب'],
      joinedForm: 'كتب',
      explanation: 'Kaf starts the word, Ta joins in the middle, and Ba finishes it — forming "kataba" (he wrote).',
    ),
    LetterJoiningExample(
      id: 'qaf_lam_ba',
      letters: ['ق', 'ل', 'ب'],
      joinedForm: 'قلب',
      explanation: 'Qaf, Lam, and Ba join smoothly to form "qalb" (heart).',
    ),
    LetterJoiningExample(
      id: 'noon_waw_raa',
      letters: ['ن', 'و', 'ر'],
      joinedForm: 'نور',
      explanation: 'Noon (beginning), Waw (middle, non-connecting after), and Raa (end) form "noor" (light).',
    ),
    LetterJoiningExample(
      id: 'seen_lam_meem',
      letters: ['س', 'ل', 'م'],
      joinedForm: 'سلم',
      explanation: 'Seen, Lam, and Meem join to form "salm" (peace).',
    ),
    LetterJoiningExample(
      id: 'meem_seen_jeem_dal',
      letters: ['م', 'س', 'ج', 'د'],
      joinedForm: 'مسجد',
      explanation: 'Meem, Seen, Jeem, and Dal chain together to form "masjid" (mosque).',
    ),
    LetterJoiningExample(
      id: 'ha_meem_dal',
      letters: ['ح', 'م', 'د'],
      joinedForm: 'حمد',
      explanation: 'Haa, Meem, and Dal join to form "hamd" (praise).',
    ),
    LetterJoiningExample(
      id: 'ya_dal',
      letters: ['ي', 'د'],
      joinedForm: 'يد',
      explanation: 'Ya (beginning form) connects to Dal (a non-connecting-after letter, so it ends the word) to form "yad" (hand).',
    ),
  ];
}
