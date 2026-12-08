import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/router/app_router.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../reminders/presentation/providers/reminder_providers.dart';
import '../../domain/jumuah_utils.dart';
import '../providers/jumuah_providers.dart';

class JumuahScreen extends ConsumerWidget {
  const JumuahScreen({super.key});

  static const int _duroodTarget = 100;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(jumuahProvider);
    final notifier = ref.read(jumuahProvider.notifier);
    final prefs = ref.watch(reminderPrefsProvider);
    final prefsNotifier = ref.read(reminderPrefsProvider.notifier);
    final friday = isFriday(DateTime.now());
    final ur = context.isUrdu;
    final jumuahTime = TimeOfDay(hour: prefs.jumuahHour, minute: prefs.jumuahMinute);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Jumuah Mode'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          PremiumCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  friday ? context.tr('Jumuah Mubarak') : context.tr('Next Jumuah is on Friday'),
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  context.tr('The best day of the week. Prepare for it and make the most of it.'),
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: () => context.pushSurah(18),
                  icon: const Icon(Icons.menu_book_rounded),
                  label: Text(context.tr('Read Surah Al Kahf')),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(context.tr('Friday checklist'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          for (var i = 0; i < kJumuahChecklist.length; i++)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: state.checked.contains(i),
              onChanged: (_) => notifier.toggle(i),
              title: Text(ur ? kJumuahChecklist[i].ur : kJumuahChecklist[i].en),
            ),
          const SizedBox(height: AppSpacing.lg),
          Text(context.tr('Durood counter'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          PremiumCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            onTap: () {
              HapticFeedback.selectionClick();
              notifier.addDurood();
            },
            child: Column(
              children: [
                Text(duroodArabic,
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.rtl,
                    style: theme.textTheme.headlineSmall?.copyWith(height: 1.8)),
                const SizedBox(height: 4),
                Text(duroodTransliteration, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
                const SizedBox(height: AppSpacing.md),
                Text('${state.durood}',
                    style: theme.textTheme.displayMedium?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary)),
                const SizedBox(height: AppSpacing.sm),
                LinearProgressIndicator(value: (state.durood / _duroodTarget).clamp(0.0, 1.0), minHeight: 8),
                const SizedBox(height: 4),
                Text('${context.tr('Tap anywhere to count')}  ·  ${context.tr('Goal')}: $_duroodTarget',
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(onPressed: notifier.resetDurood, child: Text(context.tr('Reset'))),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(context.tr('Reminders'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('Surah Al Kahf reminder')),
            subtitle: Text(context.tr('Friday morning')),
            value: prefs.kahfEnabled,
            onChanged: (v) => prefsNotifier.update(prefs.copyWith(kahfEnabled: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('Jumuah prayer reminder')),
            subtitle: Text('${context.tr('Before Jumuah')}: ${jumuahTime.format(context)}'),
            value: prefs.jumuahEnabled,
            onChanged: (v) => prefsNotifier.update(prefs.copyWith(jumuahEnabled: v)),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            enabled: prefs.jumuahEnabled,
            title: Text(context.tr('Jumuah reminder time')),
            trailing: Text(jumuahTime.format(context)),
            onTap: !prefs.jumuahEnabled
                ? null
                : () async {
                    final picked = await showTimePicker(context: context, initialTime: jumuahTime);
                    if (picked != null) {
                      prefsNotifier.update(prefs.copyWith(jumuahHour: picked.hour, jumuahMinute: picked.minute));
                    }
                  },
          ),
        ],
      ),
    );
  }
}
