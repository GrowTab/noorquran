import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../listening_experience/data/listening_experience_di.dart';
import '../../data/dua_moments_data.dart';
import '../../domain/dua_moment.dart';

class DuaMomentsScreen extends ConsumerStatefulWidget {
  const DuaMomentsScreen({super.key});

  @override
  ConsumerState<DuaMomentsScreen> createState() => _DuaMomentsScreenState();
}

IconData _iconFor(String id) => switch (id) {
      'waking' => Icons.wb_sunny_outlined,
      'sleep' => Icons.bedtime_outlined,
      'after_prayer' => Icons.mosque_outlined,
      'anxious' => Icons.favorite_border,
      'travel' => Icons.flight_takeoff_outlined,
      'leaving_home' => Icons.home_outlined,
      'eating' => Icons.restaurant_outlined,
      'friday' => Icons.star_border_rounded,
      'sick' => Icons.healing_outlined,
      'rain' => Icons.water_drop_outlined,
      _ => Icons.auto_awesome_outlined,
    };

class _DuaMomentsScreenState extends ConsumerState<DuaMomentsScreen> {
  late String _selectedId;
  late final List<String> _suggested;

  @override
  void initState() {
    super.initState();
    _suggested = suggestMomentIds(DateTime.now());
    _selectedId = _suggested.first;
  }

  @override
  void dispose() {
    ref.read(translationSpeechDataSourceProvider).stop();
    super.dispose();
  }

  Future<void> _speak(String arabic) async {
    try {
      final tts = ref.read(translationSpeechDataSourceProvider);
      await tts.stop();
      await tts.speak(arabic, languageCode: 'ar-SA');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('Audio is not available on this device.'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ur = context.isUrdu;
    final selected = kDuaMoments.firstWhere((m) => m.id == _selectedId, orElse: () => kDuaMoments.first);
    final suggested = [for (final id in _suggested) ...kDuaMoments.where((m) => m.id == id)];

    Widget chip(DuaMoment m) => Padding(
          padding: const EdgeInsetsDirectional.only(end: 8),
          child: ChoiceChip(
            avatar: Icon(_iconFor(m.id), size: 18),
            label: Text(m.title(ur)),
            selected: m.id == _selectedId,
            onSelected: (_) => setState(() => _selectedId = m.id),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Dua of the Moment'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(context.tr('Suggested for now'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(runSpacing: 8, children: [for (final m in suggested) chip(m)]),
          const SizedBox(height: AppSpacing.lg),
          Text(context.tr('All moments'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          Wrap(runSpacing: 8, children: [for (final m in kDuaMoments) chip(m)]),
          const SizedBox(height: AppSpacing.lg),
          for (final dua in selected.duas)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: PremiumCard(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(dua.arabic,
                        textAlign: TextAlign.center,
                        textDirection: TextDirection.rtl,
                        style: theme.textTheme.headlineSmall?.copyWith(height: 1.9)),
                    const SizedBox(height: AppSpacing.sm),
                    Text(dua.transliteration,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
                    const SizedBox(height: AppSpacing.md),
                    Text(ur ? dua.urdu : dua.english, style: theme.textTheme.bodyMedium, textDirection: ur ? TextDirection.rtl : null),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '${dua.reference}${dua.repeat > 1 ? '  ·  ${dua.repeat}x' : ''}',
                      style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        IconButton(
                          tooltip: context.tr('Listen'),
                          icon: const Icon(Icons.volume_up_outlined),
                          onPressed: () => _speak(dua.arabic),
                        ),
                        IconButton(
                          tooltip: context.tr('Copy'),
                          icon: const Icon(Icons.copy_rounded),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: '${dua.arabic}\n${dua.transliteration}\n${ur ? dua.urdu : dua.english}'));
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('Copied'))));
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          Text(
            context.tr('Audio uses your phone\'s text to speech voice, so pronunciation may not be perfect.'),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}
