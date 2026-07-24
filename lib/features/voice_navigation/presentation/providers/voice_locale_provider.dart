import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/voice_locale.dart';

final voiceLocaleProvider = StateProvider<VoiceLocale>((ref) => VoiceLocale.en);
