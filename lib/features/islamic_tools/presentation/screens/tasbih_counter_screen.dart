import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../../settings/presentation/widgets/profile_avatar_picker.dart';
import '../../data/constants/tasbih_phrases_data.dart';
import '../../domain/entities/azkar_item.dart';
import '../../domain/entities/tasbih_session.dart';
import '../providers/islamic_tools_providers.dart';

class _WirdItem {
  final String id;
  final String title;
  final String arabicText;
  final String meaning;
  final int defaultTarget;

  const _WirdItem({
    required this.id,
    required this.title,
    required this.arabicText,
    required this.meaning,
    required this.defaultTarget,
  });
}

class TasbihCounterScreen extends ConsumerStatefulWidget {
  const TasbihCounterScreen({super.key});

  @override
  ConsumerState<TasbihCounterScreen> createState() => _TasbihCounterScreenState();
}

class _TasbihCounterScreenState extends ConsumerState<TasbihCounterScreen> {
  final FlutterTts _tts = FlutterTts();

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  List<_WirdItem> _wirdItems(WidgetRef ref) {
    final duas = ref.watch(azkarProvider(AzkarCategory.dailyDua));
    return [
      for (final p in kTasbihPhrases)
        _WirdItem(id: p.id, title: p.title, arabicText: p.arabicText, meaning: p.meaning, defaultTarget: p.defaultTarget),
      for (final d in duas)
        _WirdItem(
          id: d.id,
          title: d.reference,
          arabicText: d.arabicText,
          meaning: d.translation,
          defaultTarget: d.repeatCount > 1 ? d.repeatCount : 10,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final session = ref.watch(tasbihSessionProvider);
    final notifier = ref.read(tasbihSessionProvider.notifier);
    final profileImagePath = ref.watch(settingsNotifierProvider).profileImagePath;
    final items = _wirdItems(ref);
    final currentIndex = items.indexWhere((i) => i.id == session.phraseId).clamp(0, items.length - 1);
    final current = items.isEmpty
        ? _WirdItem(id: session.phraseId, title: session.title, arabicText: session.arabicText, meaning: session.meaning, defaultTarget: session.target)
        : items[currentIndex];

    void selectItem(_WirdItem item) {
      notifier.selectPhrase(
        phraseId: item.id,
        title: item.title,
        arabicText: item.arabicText,
        meaning: item.meaning,
        target: item.defaultTarget,
      );
    }

    void handleTap() {
      notifier.increment();
      if (session.vibrateEnabled) HapticFeedback.lightImpact();
    }

    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('Tasbeeh'),
        actions: [
          IconButton(
            tooltip: 'Listen',
            icon: const Icon(Icons.volume_up_outlined),
            onPressed: () async {
              await _tts.setLanguage('en-US');
              await _tts.speak(current.meaning);
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: ProfileAvatar(imagePath: profileImagePath, size: 34),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxxl),
          children: [
            _WirdCard(
              item: current,
              onPrevious: items.isEmpty ? null : () => selectItem(items[(currentIndex - 1 + items.length) % items.length]),
              onNext: items.isEmpty ? null : () => selectItem(items[(currentIndex + 1) % items.length]),
            ),
            const SizedBox(height: AppSpacing.xxl),
            _CounterRing(
              count: session.count,
              target: session.target,
              onTap: handleTap,
              onTargetTap: () => _showTargetPicker(context, session.target, notifier),
            ),
            const SizedBox(height: AppSpacing.xxl),
            Material(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: handleTap,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.touch_app_outlined, color: Colors.white),
                      SizedBox(width: AppSpacing.sm),
                      Text('TAP TO COUNT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _RoundIconAction(icon: Icons.refresh_rounded, label: 'Reset', onTap: notifier.reset),
                const SizedBox(width: AppSpacing.xxxl),
                _RoundIconAction(
                  icon: session.vibrateEnabled ? Icons.vibration : Icons.mobile_off_outlined,
                  label: 'Vibrate',
                  active: session.vibrateEnabled,
                  onTap: notifier.toggleVibrate,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.emoji_events_outlined,
                    iconColor: AppColors.accentGold,
                    label: 'Daily Total',
                    value: NumberFormat.decimalPattern().format(session.dailyTotal),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _StatCard(
                    icon: Icons.local_fire_department_outlined,
                    iconColor: AppColors.primary,
                    label: 'Streak',
                    value: '${session.streakDays} Days',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xxl),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('History', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                TextButton(
                  onPressed: session.history.isEmpty ? null : () => _showFullHistory(context, session.history),
                  child: const Text('View All'),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (session.history.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
                child: Text(
                  'Complete a cycle to see it here.',
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              )
            else
              for (final entry in session.history.take(3)) _HistoryTile(entry: entry),
          ],
        ),
      ),
    );
  }

  void _showTargetPicker(BuildContext context, int currentTarget, TasbihSessionNotifier notifier) {
    const presets = [33, 34, 99, 100];
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            for (final value in presets)
              ListTile(
                title: Text('$value'),
                trailing: value == currentTarget ? const Icon(Icons.check) : null,
                onTap: () {
                  notifier.setTarget(value);
                  Navigator.pop(sheetContext);
                },
              ),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Custom'),
              trailing: presets.contains(currentTarget) ? null : Text('$currentTarget'),
              onTap: () {
                Navigator.pop(sheetContext);
                _showCustomTargetDialog(context, currentTarget, notifier);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomTargetDialog(BuildContext context, int currentTarget, TasbihSessionNotifier notifier) {
    final controller = TextEditingController(text: '$currentTarget');
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Custom Target'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(hintText: 'e.g. 500', suffixText: 'reps'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final value = int.tryParse(controller.text);
              if (value != null && value > 0) {
                notifier.setTarget(value);
                Navigator.pop(dialogContext);
              }
            },
            child: const Text('Set'),
          ),
        ],
      ),
    );
  }

  void _showFullHistory(BuildContext context, List<TasbihHistoryEntry> history) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, controller) => ListView(
          controller: controller,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          children: [for (final entry in history) _HistoryTile(entry: entry)],
        ),
      ),
    );
  }
}

class _WirdCard extends StatelessWidget {
  final _WirdItem item;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const _WirdCard({required this.item, this.onPrevious, this.onNext});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl, horizontal: AppSpacing.md),
        child: Row(
          children: [
            IconButton(icon: const Icon(Icons.chevron_left), onPressed: onPrevious),
            Expanded(
              child: Column(
                children: [
                  Text(
                    item.arabicText,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.arabicAyah(fontSize: 30, color: AppColors.primaryDark, height: 1.6),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    item.title,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.titleMedium?.copyWith(color: AppColors.accentGold, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    item.meaning.toUpperCase(),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
            IconButton(icon: const Icon(Icons.chevron_right), onPressed: onNext),
          ],
        ),
      ),
    );
  }
}

class _CounterRing extends StatelessWidget {
  final int count;
  final int target;
  final VoidCallback onTap;
  final VoidCallback onTargetTap;

  const _CounterRing({required this.count, required this.target, required this.onTap, required this.onTargetTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = target > 0 ? (count / target).clamp(0.0, 1.0) : 0.0;
    return Center(
      child: GestureDetector(
        onTap: onTap,
        child: SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 220,
                height: 220,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 6,
                  backgroundColor: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                  valueColor: const AlwaysStoppedAnimation(AppColors.primary),
                ),
              ),
              Container(
                width: 188,
                height: 188,
                decoration: BoxDecoration(shape: BoxShape.circle, color: theme.cardTheme.color),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$count', style: theme.textTheme.displayLarge?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: AppSpacing.xs),
                  InkWell(
                    onTap: onTargetTap,
                    borderRadius: AppRadius.smRadius,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.xs),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Target: ', style: theme.textTheme.bodyMedium),
                          Text('$target', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.primary)),
                          const Icon(Icons.keyboard_arrow_down_rounded, size: 18),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundIconAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool active;

  const _RoundIconAction({required this.icon, required this.label, required this.onTap, this.active = true});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Material(
          color: theme.cardTheme.color,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Icon(icon, color: active ? theme.colorScheme.onSurface : theme.colorScheme.onSurface.withValues(alpha: 0.4)),
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(label, style: theme.textTheme.labelMedium),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _StatCard({required this.icon, required this.iconColor, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(height: AppSpacing.sm),
            Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
            Text(label, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final TasbihHistoryEntry entry;

  const _HistoryTile({required this.entry});

  String _dayLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final entryDay = DateTime(date.year, date.month, date.day);
    final diff = today.difference(entryDay).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return DateFormat('d MMM').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withValues(alpha: 0.12),
            child: const Icon(Icons.history_rounded, color: AppColors.primary, size: 18),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.title, style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                Text(
                  '${_dayLabel(entry.completedAt)} • ${DateFormat.jm().format(entry.completedAt)}',
                  style: theme.textTheme.labelMedium,
                ),
              ],
            ),
          ),
          Text('${entry.count}/${entry.target}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
