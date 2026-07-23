import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/translation_edition.dart';

final availableTranslationsProvider = Provider<List<TranslationEdition>>((ref) => kAvailableTranslations);

TranslationEdition translationByIdentifier(String identifier) => kAvailableTranslations.firstWhere(
      (t) => t.identifier == identifier,
      orElse: () => kAvailableTranslations.first,
    );
