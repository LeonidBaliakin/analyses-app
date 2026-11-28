enum AppLanguage { system, ru, en }

enum AppThemeMode { system, light, dark }

final class AppPreferences {
  const AppPreferences({
    this.language = AppLanguage.system,
    this.themeMode = AppThemeMode.system,
    this.introductionCompleted = false,
    this.chartVisibility = const {},
    this.uiSelections = const {},
  });

  final AppLanguage language;
  final AppThemeMode themeMode;
  final bool introductionCompleted;
  final Map<String, bool> chartVisibility;

  /// Device-only UI identifiers. Contains no medical values or documents.
  final Map<String, List<String>> uiSelections;

  AppPreferences copyWith({
    AppLanguage? language,
    AppThemeMode? themeMode,
    bool? introductionCompleted,
    Map<String, bool>? chartVisibility,
    Map<String, List<String>>? uiSelections,
  }) => AppPreferences(
    language: language ?? this.language,
    themeMode: themeMode ?? this.themeMode,
    introductionCompleted: introductionCompleted ?? this.introductionCompleted,
    chartVisibility: chartVisibility ?? this.chartVisibility,
    uiSelections: uiSelections ?? this.uiSelections,
  );
}
