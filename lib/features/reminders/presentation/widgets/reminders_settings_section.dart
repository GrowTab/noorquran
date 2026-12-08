import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_strings.dart';
import '../providers/reminder_providers.dart';

/// Switches and time picker for the verse of the day and Islamic event reminders.
class RemindersSettingsSection extends ConsumerWidget {
  const RemindersSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(reminderPrefsProvider);
    final notifier = ref.read(reminderPrefsProvider.notifier);
    final time = TimeOfDay(hour: prefs.hour, minute: prefs.minute);

    return Column(
      children: [
        SwitchListTile(
          title: Text(context.tr('Verse of the day reminder')),
          subtitle: Text(context.tr('A gentle daily notification with a verse to read')),
          value: prefs.verseEnabled,
          onChanged: (v) => notifier.update(prefs.copyWith(verseEnabled: v)),
        ),
        ListTile(
          enabled: prefs.verseEnabled,
          title: Text(context.tr('Reminder time')),
          trailing: Text(time.format(context)),
          onTap: !prefs.verseEnabled
              ? null
              : () async {
                  final picked = await showTimePicker(context: context, initialTime: time);
                  if (picked != null) {
                    notifier.update(prefs.copyWith(hour: picked.hour, minute: picked.minute));
                  }
                },
        ),
        SwitchListTile(
          title: Text(context.tr('Islamic events reminders')),
          subtitle: Text(context.tr('Eid, Laylat al Qadr, Ramadan and more, the evening before')),
          value: prefs.eventsEnabled,
          onChanged: (v) => notifier.update(prefs.copyWith(eventsEnabled: v)),
        ),
        SwitchListTile(
          title: Text(context.tr('Surah Al Kahf reminder')),
          subtitle: Text(context.tr('Friday morning')),
          value: prefs.kahfEnabled,
          onChanged: (v) => notifier.update(prefs.copyWith(kahfEnabled: v)),
        ),
        SwitchListTile(
          title: Text(context.tr('Jumuah prayer reminder')),
          subtitle: Text(context.tr('Set the time in Jumuah Mode')),
          value: prefs.jumuahEnabled,
          onChanged: (v) => notifier.update(prefs.copyWith(jumuahEnabled: v)),
        ),
        SwitchListTile(
          title: Text(context.tr('White days reminders')),
          subtitle: Text(context.tr('Fasting on the 13th, 14th and 15th of each month')),
          value: prefs.whiteDaysEnabled,
          onChanged: (v) => notifier.update(prefs.copyWith(whiteDaysEnabled: v)),
        ),
      ],
    );
  }
}
