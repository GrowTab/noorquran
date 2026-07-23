/// Domain-level theme preference — kept independent of Flutter's own
/// `ThemeMode` so the domain layer has no Flutter dependency. Mapped to
/// `ThemeMode` at the presentation boundary.
enum AppThemeMode { light, dark, system }
