import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_button.dart';
import '../../../../common/widgets/premium_card.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../data/learn_quran_di.dart';
import '../../domain/entities/letter_joining_example.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/joining_letters_providers.dart';

/// Module 4: worked examples of separate letters joining into connected
/// forms, followed by a simple 4-pair matching exercise.
class JoiningLettersScreen extends ConsumerStatefulWidget {
  const JoiningLettersScreen({super.key});

  @override
  ConsumerState<JoiningLettersScreen> createState() => _JoiningLettersScreenState();
}

class _JoiningLettersScreenState extends ConsumerState<JoiningLettersScreen> {
  bool _showMatching = false;

  @override
  Widget build(BuildContext context) {
    final examples = ref.watch(allJoiningExamplesProvider);
    final theme = Theme.of(context);

    if (_showMatching) {
      return _MatchingExercise(
        examples: examples.take(4).toList(),
        onDone: () async {
          await ref.read(recordLessonCompletionProvider).call(
                kJoiningLettersLessonId,
                LearnQuranModuleType.joiningLetters,
                xpEarned: kJoiningLettersLessonXp,
              );
          if (mounted) setState(() => _showMatching = false);
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Joining Letters')),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl, AppSpacing.sm, AppSpacing.xl, AppSpacing.xxl),
          itemCount: examples.length + 1,
          itemBuilder: (context, index) {
            if (index == examples.length) {
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.md),
                child: PremiumButton(
                  label: 'Matching Exercise',
                  icon: Icons.extension_outlined,
                  expand: true,
                  onPressed: () => setState(() => _showMatching = true),
                ),
              );
            }
            final example = examples[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: PremiumCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Wrap(
                          spacing: AppSpacing.xs + 2,
                          children: example.letters
                              .map((l) => Text(l,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(color: AppColors.primary)))
                              .toList(),
                        ),
                        const SizedBox(width: AppSpacing.lg),
                        Icon(Icons.arrow_forward_rounded, color: AppColors.accentGold)
                            .animate(onPlay: (c) => c.repeat())
                            .fadeIn(duration: 500.ms)
                            .then()
                            .fadeOut(duration: 500.ms),
                        const SizedBox(width: AppSpacing.lg),
                        Text(example.joinedForm,
                            style: theme.textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(example.explanation, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ).animate().fadeIn(duration: 250.ms, delay: (30 * index).ms).slideY(begin: 0.05, end: 0);
          },
        ),
      ),
    );
  }
}

class _MatchingExercise extends StatefulWidget {
  final List<LetterJoiningExample> examples;
  final VoidCallback onDone;

  const _MatchingExercise({required this.examples, required this.onDone});

  @override
  State<_MatchingExercise> createState() => _MatchingExerciseState();
}

class _MatchingExerciseState extends State<_MatchingExercise> {
  String? _selectedLeft;
  final Set<String> _matched = {};
  late List<LetterJoiningExample> _shuffledRight;

  @override
  void initState() {
    super.initState();
    _shuffledRight = [...widget.examples]..shuffle(Random());
  }

  void _tapLeft(String id) {
    setState(() => _selectedLeft = id);
  }

  void _tapRight(String id) {
    if (_selectedLeft == null) return;
    if (_selectedLeft == id) {
      setState(() {
        _matched.add(id);
        _selectedLeft = null;
      });
      if (_matched.length == widget.examples.length) {
        Future.delayed(const Duration(milliseconds: 400), widget.onDone);
      }
    } else {
      setState(() => _selectedLeft = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Match the Letters')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            children: [
              Text('Tap the separate letters, then tap their joined form.',
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.xl),
              Expanded(
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        children: widget.examples.map((e) {
                          final isMatched = _matched.contains(e.id);
                          final isSelected = _selectedLeft == e.id;
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
                            child: _MatchTile(
                              text: e.letters.join(' '),
                              matched: isMatched,
                              selected: isSelected,
                              onTap: isMatched ? null : () => _tapLeft(e.id),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        children: _shuffledRight.map((e) {
                          final isMatched = _matched.contains(e.id);
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs + 2),
                            child: _MatchTile(
                              text: e.joinedForm,
                              matched: isMatched,
                              selected: false,
                              onTap: isMatched ? null : () => _tapRight(e.id),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              ),
              Text('${_matched.length} / ${widget.examples.length} matched',
                  style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchTile extends StatelessWidget {
  final String text;
  final bool matched;
  final bool selected;
  final VoidCallback? onTap;

  const _MatchTile({required this.text, required this.matched, required this.selected, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color color = theme.colorScheme.surfaceContainerHigh;
    if (matched) color = AppColors.success.withValues(alpha: 0.22);
    if (selected) color = AppColors.primary.withValues(alpha: 0.2);
    return Material(
      color: color,
      borderRadius: AppRadius.smRadius,
      child: InkWell(
        borderRadius: AppRadius.smRadius,
        onTap: onTap,
        child: Container(
          height: 52,
          alignment: Alignment.center,
          child: Text(text, style: theme.textTheme.titleMedium),
        ),
      ),
    ).animate(target: matched ? 1 : 0).scaleXY(begin: 1, end: 0.97, duration: 200.ms);
  }
}
