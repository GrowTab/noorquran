import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/last_read.dart';

/// "Continue Reading" card showing the user's last saved position, or an
/// invitation to start reading when [lastRead] is null.
class ContinueReadingCard extends StatelessWidget {
  final LastRead? lastRead;
  final VoidCallback onTap;

  /// Toggles whether reading progress keeps auto-updating from the Reader
  /// screen. Null when there's no saved position yet (nothing to pause).
  final VoidCallback? onTogglePause;

  const ContinueReadingCard({
    super.key,
    required this.lastRead,
    required this.onTap,
    this.onTogglePause,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isPaused = lastRead?.isPaused ?? false;
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [AppColors.primary, AppColors.primaryDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lastRead == null ? 'Start Reading' : (isPaused ? 'Paused' : 'Continue Reading'),
                    style: theme.textTheme.labelLarge?.copyWith(color: Colors.white70),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    lastRead == null ? 'Al-Fatihah' : lastRead!.surahNameEnglish,
                    style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                  if (lastRead != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Ayah ${lastRead!.ayahNumber} · Page ${lastRead!.page}',
                      style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                    ),
                  ],
                ],
              ),
            ),
            Text(
              lastRead == null ? 'الفاتحة' : lastRead!.surahNameArabic,
              style: AppTextStyles.arabicAyah(fontSize: 28, color: AppColors.accentGold, height: 1),
            ),
            const SizedBox(width: 8),
            if (onTogglePause != null)
              IconButton(
                tooltip: isPaused ? 'Resume tracking progress' : 'Pause tracking progress',
                onPressed: onTogglePause,
                icon: Icon(
                  isPaused ? Icons.play_circle_fill_rounded : Icons.pause_circle_filled_rounded,
                  color: Colors.white,
                  size: 40,
                ),
              )
            else
              const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 40),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.08, end: 0);
  }
}
