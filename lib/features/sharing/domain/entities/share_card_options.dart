import 'package:equatable/equatable.dart';

/// Visual background treatment for a verse share card.
enum ShareBackgroundStyle { solid, gradient, pattern }

/// Output aspect ratio / canvas size for a verse share card.
enum ShareCardFormat { square, story, landscape }

extension ShareCardFormatSize on ShareCardFormat {
  double get aspectRatio => switch (this) {
        ShareCardFormat.square => 1,
        ShareCardFormat.story => 9 / 16,
        ShareCardFormat.landscape => 16 / 9,
      };

  String get label => switch (this) {
        ShareCardFormat.square => 'Square',
        ShareCardFormat.story => 'Story',
        ShareCardFormat.landscape => 'Landscape',
      };
}

extension ShareBackgroundStyleLabel on ShareBackgroundStyle {
  String get label => switch (this) {
        ShareBackgroundStyle.solid => 'Solid',
        ShareBackgroundStyle.gradient => 'Gradient',
        ShareBackgroundStyle.pattern => 'Pattern',
      };
}

/// User-chosen rendering options for a verse share card.
class ShareCardOptions extends Equatable {
  final bool showTranslation;
  final ShareBackgroundStyle backgroundStyle;
  final ShareCardFormat format;

  const ShareCardOptions({
    this.showTranslation = true,
    this.backgroundStyle = ShareBackgroundStyle.gradient,
    this.format = ShareCardFormat.square,
  });

  ShareCardOptions copyWith({
    bool? showTranslation,
    ShareBackgroundStyle? backgroundStyle,
    ShareCardFormat? format,
  }) =>
      ShareCardOptions(
        showTranslation: showTranslation ?? this.showTranslation,
        backgroundStyle: backgroundStyle ?? this.backgroundStyle,
        format: format ?? this.format,
      );

  @override
  List<Object?> get props => [showTranslation, backgroundStyle, format];
}
