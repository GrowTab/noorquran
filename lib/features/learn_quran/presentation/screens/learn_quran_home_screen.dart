import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/progress_ring.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/lesson_progress.dart';
import '../providers/learn_quran_home_providers.dart';

class _ModuleInfo {
  final LearnQuranModuleType type;
  final String title;
  final IconData icon;
  final Color color;
  final bool isAvailable;

  const _ModuleInfo({
    required this.type,
    required this.title,
    required this.icon,
    required this.color,
    this.isAvailable = false,
  });
}

const List<_ModuleInfo> _kModules = [
  _ModuleInfo(
    type: LearnQuranModuleType.alphabet,
    title: 'Arabic Alphabet',
    icon: Icons.abc_rounded,
    color: Color(0xFF0F6E5C),
    isAvailable: true,
  ),
  _ModuleInfo(type: LearnQuranModuleType.letterShapes, title: 'Letter Shapes', icon: Icons.text_fields_rounded, color: Color(0xFF6D5DD3), isAvailable: true),
  _ModuleInfo(type: LearnQuranModuleType.harakat, title: 'Harakat', icon: Icons.stacked_line_chart_rounded, color: Color(0xFFC9A24B), isAvailable: true),
  _ModuleInfo(type: LearnQuranModuleType.joiningLetters, title: 'Joining Letters', icon: Icons.link_rounded, color: Color(0xFF2E86AB), isAvailable: true),
  _ModuleInfo(type: LearnQuranModuleType.tajweed, title: 'Tajweed', icon: Icons.graphic_eq_rounded, color: Color(0xFFE07A5F), isAvailable: true),
  _ModuleInfo(type: LearnQuranModuleType.pronunciation, title: 'Pronunciation', icon: Icons.record_voice_over_rounded, color: Color(0xFF3D9683), isAvailable: true),
  _ModuleInfo(type: LearnQuranModuleType.interactiveReading, title: 'Interactive Reading', icon: Icons.menu_book_rounded, color: Color(0xFF9C6644), isAvailable: true),
  _ModuleInfo(type: LearnQuranModuleType.surahs, title: 'Short Surahs', icon: Icons.auto_stories_rounded, color: Color(0xFF457B9D), isAvailable: true),
  _ModuleInfo(type: LearnQuranModuleType.practice, title: 'Practice Mode', icon: Icons.mic_rounded, color: Color(0xFFB5838D), isAvailable: true),
  _ModuleInfo(type: LearnQuranModuleType.dailyLessons, title: 'Daily Lessons', icon: Icons.calendar_today_rounded, color: Color(0xFF6A994E), isAvailable: true),
  _ModuleInfo(type: LearnQuranModuleType.quiz, title: 'Quiz', icon: Icons.quiz_rounded, color: Color(0xFFBC6C25), isAvailable: true),
];

void _openModule(BuildContext context, LearnQuranModuleType type) {
  switch (type) {
    case LearnQuranModuleType.alphabet:
      context.pushLearnQuranAlphabet();
    case LearnQuranModuleType.letterShapes:
      context.pushLearnQuranLetterShapes();
    case LearnQuranModuleType.harakat:
      context.pushLearnQuranHarakat();
    case LearnQuranModuleType.joiningLetters:
      context.pushLearnQuranJoiningLetters();
    case LearnQuranModuleType.tajweed:
      context.pushLearnQuranTajweed();
    case LearnQuranModuleType.pronunciation:
      context.pushLearnQuranPronunciation();
    case LearnQuranModuleType.interactiveReading:
      context.pushLearnQuranReading();
    case LearnQuranModuleType.surahs:
      context.pushLearnQuranSurahs();
    case LearnQuranModuleType.practice:
      context.pushLearnQuranPractice();
    case LearnQuranModuleType.dailyLessons:
      context.pushLearnQuranDailyLessons();
    case LearnQuranModuleType.quiz:
      context.pushLearnQuranQuiz();
  }
}

/// Dashboard for the Learn Quran feature: learner stats header plus the
/// 11-module map. Every module now opens a working screen.
class LearnQuranHomeScreen extends ConsumerWidget {
  const LearnQuranHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final stats = ref.watch(learnerStatsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Learn Quran')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
          children: [
            _StatsHeader(
              level: stats.level,
              xp: stats.totalXp,
              levelProgress: stats.levelProgress,
              streak: stats.currentStreak,
            ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, end: 0),
            const SizedBox(height: AppSpacing.xxl),
            Text('Modules', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.md),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _kModules.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.15,
              ),
              itemBuilder: (context, index) {
                final module = _kModules[index];
                final progress = ref.watch(moduleProgressProvider(module.type));
                final completedCount = progress.where((p) => p.status == LessonStatus.completed).length;
                return _ModuleCard(
                  module: module,
                  completedCount: completedCount,
                  onTap: module.isAvailable ? () => _openModule(context, module.type) : null,
                ).animate().fadeIn(duration: 300.ms, delay: (40 * index).ms).scale(
                      begin: const Offset(0.92, 0.92),
                      end: const Offset(1, 1),
                      duration: 300.ms,
                      delay: (40 * index).ms,
                    );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _StatsHeader extends StatelessWidget {
  final int level;
  final int xp;
  final double levelProgress;
  final int streak;

  const _StatsHeader({required this.level, required this.xp, required this.levelProgress, required this.streak});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [theme.colorScheme.primary, theme.colorScheme.primaryContainer],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: AppRadius.xlRadius,
        boxShadow: AppShadows.floating(dark: isDark),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Level $level', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                const SizedBox(height: AppSpacing.xs),
                Text('$xp XP total', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
                const SizedBox(height: AppSpacing.md),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: levelProgress,
                    minHeight: 8,
                    backgroundColor: Colors.white.withValues(alpha: 0.25),
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Column(
            children: [
              const Icon(Icons.local_fire_department_rounded, color: Colors.orangeAccent, size: 32),
              const SizedBox(height: AppSpacing.xs),
              Text('$streak', style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
              Text('day streak', style: theme.textTheme.bodySmall?.copyWith(color: Colors.white.withValues(alpha: 0.85))),
            ],
          ),
        ],
      ),
    );
  }
}

class _ModuleCard extends StatelessWidget {
  final _ModuleInfo module;
  final int completedCount;
  final VoidCallback? onTap;

  const _ModuleCard({required this.module, required this.completedCount, this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final locked = !module.isAvailable;

    return Container(
      decoration: BoxDecoration(
        color: locked ? theme.colorScheme.surfaceContainerHighest : theme.colorScheme.surface,
        borderRadius: AppRadius.lgRadius,
        boxShadow: AppShadows.subtle(dark: isDark),
        border: Border.all(color: module.color.withValues(alpha: locked ? 0 : 0.16)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.lgRadius,
        child: InkWell(
          borderRadius: AppRadius.lgRadius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: locked ? theme.colorScheme.outlineVariant : module.color,
                    borderRadius: AppRadius.mdRadius,
                  ),
                  child: Icon(module.icon, color: Colors.white),
                ),
                const Spacer(),
                Text(
                  module.title,
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                if (locked)
                  Text('Coming soon', style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.outline))
                else
                  Row(
                    children: [
                      SizedBox(
                        width: 14,
                        height: 14,
                        child: ProgressRing(
                          progress: completedCount > 0 ? 1 : 0,
                          size: 14,
                          strokeWidth: 2,
                          color: module.color,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          '$completedCount lessons done',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
