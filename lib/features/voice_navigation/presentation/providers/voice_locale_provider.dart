import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/voice_locale.dart';

/// Language the user has selected for voice commands. Session-only for
/// now (mirrors the Reader's session-only font-size provider) — persisting
/// it would mean extending `AppSettings`, out of scope for this module.
final voiceLocaleProvider = StateProvider<VoiceLocale>((ref) => VoiceLocale.en);
