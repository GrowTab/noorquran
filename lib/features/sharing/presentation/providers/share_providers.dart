import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/share_card_options.dart';

class ShareCardOptionsNotifier extends Notifier<ShareCardOptions> {
  @override
  ShareCardOptions build() => const ShareCardOptions();

  void setShowTranslation(bool value) => state = state.copyWith(showTranslation: value);

  void setBackgroundStyle(ShareBackgroundStyle style) => state = state.copyWith(backgroundStyle: style);

  void setFormat(ShareCardFormat format) => state = state.copyWith(format: format);
}

final shareCardOptionsProvider = NotifierProvider<ShareCardOptionsNotifier, ShareCardOptions>(
  ShareCardOptionsNotifier.new,
);
