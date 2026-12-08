import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/urdu_defaults.dart';
import '../../../tafsir/presentation/providers/tafsir_providers.dart';
import '../providers/settings_providers.dart';

/// Lets the user pick the app language. Choosing Urdu also switches the
/// translation and tafsir to Urdu, and the voice commands follow the app
/// language (see voiceLocaleProvider).
class LanguageSettingsSection extends ConsumerWidget {
  const LanguageSettingsSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(appLanguageProvider);

    return SegmentedButton<AppLanguage>(
      segments: [
        for (final l in AppLanguage.values) ButtonSegment(value: l, label: Text(l.nativeName)),
      ],
      selected: {current},
      onSelectionChanged: (s) async {
        final language = s.first;
        await ref.read(appLanguageProvider.notifier).set(language);
        if (language != AppLanguage.ur) return;

        ref.read(settingsNotifierProvider.notifier).setTranslationEdition(urduTranslationEdition);
        try {
          final sources = await ref.read(tafsirSourcesProvider.future);
          final urdu = sources.where((x) => x.languageName.toLowerCase() == 'urdu').firstOrNull;
          if (urdu != null) await ref.read(preferredTafsirSourceProvider.notifier).select(urdu.id);
        } catch (_) {
          // Offline: the tafsir screen still defaults to Urdu when available.
        }
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(trFor('ur', 'Urdu translation and tafsir are now selected'))),
          );
        }
      },
    );
  }
}
