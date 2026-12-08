import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/app_language.dart';
import '../../domain/entities/voice_locale.dart';

/// Voice command language. Follows the app language (Urdu app gives Urdu
/// commands) until the user picks a voice language manually.
final voiceLocaleProvider = StateProvider<VoiceLocale>(
  (ref) => ref.watch(appLanguageProvider) == AppLanguage.ur ? VoiceLocale.ur : VoiceLocale.en,
);
