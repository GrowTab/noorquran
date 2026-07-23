import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor_quran/features/sharing/domain/entities/share_card_options.dart';
import 'package:noor_quran/features/sharing/presentation/providers/share_providers.dart';

void main() {
  test('default options are translation-on, gradient, square', () {
    const options = ShareCardOptions();

    expect(options.showTranslation, isTrue);
    expect(options.backgroundStyle, ShareBackgroundStyle.gradient);
    expect(options.format, ShareCardFormat.square);
  });

  test('copyWith only changes the given fields', () {
    const options = ShareCardOptions();

    final updated = options.copyWith(format: ShareCardFormat.story);

    expect(updated.format, ShareCardFormat.story);
    expect(updated.showTranslation, options.showTranslation);
    expect(updated.backgroundStyle, options.backgroundStyle);
  });

  test('ShareCardOptionsNotifier updates state via setters', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(shareCardOptionsProvider.notifier).setFormat(ShareCardFormat.landscape);
    container.read(shareCardOptionsProvider.notifier).setBackgroundStyle(ShareBackgroundStyle.solid);
    container.read(shareCardOptionsProvider.notifier).setShowTranslation(false);

    final state = container.read(shareCardOptionsProvider);
    expect(state.format, ShareCardFormat.landscape);
    expect(state.backgroundStyle, ShareBackgroundStyle.solid);
    expect(state.showTranslation, isFalse);
  });
}
