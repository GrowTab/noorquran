import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../common/widgets/premium_card.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../islamic_calendar/domain/hijri_calendar.dart';
import '../../../reminders/presentation/providers/reminder_providers.dart';
import '../../domain/zakat_calculator.dart';
import '../providers/zakat_providers.dart';

class ZakatScreen extends ConsumerWidget {
  const ZakatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final form = ref.watch(zakatFormProvider);
    final result = ref.watch(zakatResultProvider);
    final payments = ref.watch(zakatPaymentsProvider);
    final prefs = ref.watch(reminderPrefsProvider);
    final lang = ref.watch(appLanguageProvider).name;
    final monthNames = lang == 'ur' ? hijriMonthNamesUr : hijriMonthNamesEn;
    final basisGold = form['basis'] == 'gold';

    // Zakat paid since the last due date (or the last 12 months as a fallback).
    final since = DateTime.now().subtract(const Duration(days: 354));
    final paidZakat = payments.where((p) => p.isZakat && p.date.isAfter(since)).fold<double>(0, (a, p) => a + p.amount);
    final remaining = (result.zakatDue - paidZakat).clamp(0, double.infinity);

    String money(double v) => v.toStringAsFixed(v == v.roundToDouble() ? 0 : 2);

    Widget field(String key, String label, {String? help}) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: TextFormField(
            key: ValueKey('zakat_$key'),
            initialValue: form[key],
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
            decoration: InputDecoration(labelText: context.tr(label), helperText: help == null ? null : context.tr(help)),
            onChanged: (v) => ref.read(zakatFormProvider.notifier).set(key, v),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('Zakat and Sadaqah'))),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Text(context.tr('Prices per gram (enter today\'s market price in your currency)'),
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          field('silverPrice', 'Silver price per gram'),
          field('goldPrice', 'Gold price per gram'),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(context.tr('Silver nisab'))),
              ButtonSegment(value: true, label: Text(context.tr('Gold nisab'))),
            ],
            selected: {basisGold},
            onSelectionChanged: (s) => ref.read(zakatFormProvider.notifier).set('basis', s.first ? 'gold' : 'silver'),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(context.tr('Your wealth'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: AppSpacing.sm),
          field('cash', 'Cash in hand'),
          field('bank', 'Bank savings'),
          field('goldGrams', 'Gold (grams)'),
          field('silverGrams', 'Silver (grams)'),
          field('investments', 'Shares and investments'),
          field('business', 'Business stock for sale'),
          field('owed', 'Money owed to you (expected back)'),
          field('debts', 'Debts you owe now', help: 'Subtracted from your wealth'),
          const SizedBox(height: AppSpacing.md),
          PremiumCard(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('Result'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpacing.sm),
                _Line(label: context.tr('Total assets'), value: money(result.totalAssets)),
                _Line(label: context.tr('Debts'), value: money(result.debts)),
                _Line(label: context.tr('Net wealth'), value: money(result.netWealth)),
                _Line(label: context.tr('Nisab'), value: result.pricesMissing ? '?' : money(result.nisabValue)),
                const Divider(),
                if (result.pricesMissing)
                  Text(context.tr('Enter the price per gram to compare with the nisab.'), style: theme.textTheme.bodyMedium)
                else if (!result.isDue)
                  Text(context.tr('Your wealth is below the nisab, so zakat is not due.'), style: theme.textTheme.bodyMedium)
                else ...[
                  Text(context.tr('Zakat due (2.5%)'), style: theme.textTheme.labelLarge),
                  Text(money(result.zakatDue),
                      style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary)),
                  if (paidZakat > 0)
                    Text('${context.tr('Already paid')}: ${money(paidZakat)}  ·  ${context.tr('Remaining')}: ${money(remaining.toDouble())}',
                        style: theme.textTheme.bodySmall),
                ],
                const SizedBox(height: AppSpacing.sm),
                Text(
                  context.tr('Zakat applies to wealth held for a full lunar year. This is a guide; ask a scholar about your own case.'),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurface.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(context.tr('Yearly reminder'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(context.tr('Remind me on my zakat date')),
            subtitle: Text('${prefs.zakatDay} ${monthNames[prefs.zakatMonth - 1]}'),
            value: prefs.zakatEnabled,
            onChanged: (v) => ref.read(reminderPrefsProvider.notifier).update(prefs.copyWith(zakatEnabled: v)),
          ),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<int>(
                  value: prefs.zakatMonth,
                  decoration: InputDecoration(labelText: context.tr('Hijri month')),
                  items: [for (var m = 1; m <= 12; m++) DropdownMenuItem(value: m, child: Text(monthNames[m - 1]))],
                  onChanged: (m) {
                    if (m != null) ref.read(reminderPrefsProvider.notifier).update(prefs.copyWith(zakatMonth: m));
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              SizedBox(
                width: 110,
                child: DropdownButtonFormField<int>(
                  value: prefs.zakatDay,
                  decoration: InputDecoration(labelText: context.tr('Day')),
                  items: [for (var d = 1; d <= 30; d++) DropdownMenuItem(value: d, child: Text('$d'))],
                  onChanged: (d) {
                    if (d != null) ref.read(reminderPrefsProvider.notifier).update(prefs.copyWith(zakatDay: d));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xl),
          Row(
            children: [
              Expanded(
                child: Text(context.tr('Payments'), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              TextButton.icon(
                onPressed: () => _addPayment(context, ref),
                icon: const Icon(Icons.add),
                label: Text(context.tr('Add')),
              ),
            ],
          ),
          if (payments.isEmpty)
            Text(context.tr('Record zakat and sadaqah you give to track it.'), style: theme.textTheme.bodySmall)
          else
            for (var i = 0; i < payments.length; i++)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(payments[i].isZakat ? Icons.volunteer_activism_outlined : Icons.favorite_border),
                title: Text(money(payments[i].amount)),
                subtitle: Text(
                  '${payments[i].isZakat ? context.tr('Zakat') : context.tr('Sadaqah')}  ·  '
                  '${payments[i].date.day}/${payments[i].date.month}/${payments[i].date.year}',
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => ref.read(zakatPaymentsProvider.notifier).removeAt(i),
                ),
              ),
        ],
      ),
    );
  }

  Future<void> _addPayment(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    var isZakat = true;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(context.tr('Add payment')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(labelText: context.tr('Amount')),
              ),
              const SizedBox(height: AppSpacing.md),
              SegmentedButton<bool>(
                segments: [
                  ButtonSegment(value: true, label: Text(context.tr('Zakat'))),
                  ButtonSegment(value: false, label: Text(context.tr('Sadaqah'))),
                ],
                selected: {isZakat},
                onSelectionChanged: (s) => setState(() => isZakat = s.first),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: Text(context.tr('Cancel'))),
            FilledButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(context.tr('Save'))),
          ],
        ),
      ),
    );
    final amount = parseAmount(controller.text);
    controller.dispose();
    if (saved == true && amount > 0) {
      await ref.read(zakatPaymentsProvider.notifier).add(ZakatPayment(date: DateTime.now(), amount: amount, isZakat: isZakat));
    }
  }
}

class _Line extends StatelessWidget {
  final String label;
  final String value;

  const _Line({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label), Text(value, style: const TextStyle(fontWeight: FontWeight.w700))]),
      );
}
