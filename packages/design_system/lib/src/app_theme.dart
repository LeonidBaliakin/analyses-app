import 'package:material_ui/material_ui.dart';

import 'orange_palette.dart';

abstract final class AppTheme {
  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final p = brightness == Brightness.light
        ? OrangePalette.light
        : OrangePalette.dark;
    final colors = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      primaryContainer: p.accentSoft,
      onPrimaryContainer: p.accentInk,
      secondary: p.secondary,
      onSecondary: p.card,
      secondaryContainer: p.accentSoft,
      onSecondaryContainer: p.accentInk,
      tertiary: p.warningInk,
      onTertiary: p.card,
      tertiaryContainer: p.orangeSoft,
      onTertiaryContainer: p.warningInk,
      surface: p.card,
      onSurface: p.ink,
      surfaceDim: p.paper,
      surfaceBright: p.card,
      surfaceContainerLowest: p.card,
      surfaceContainerLow: p.card,
      surfaceContainer: p.paper,
      surfaceContainerHigh: p.mutedSurface,
      surfaceContainerHighest: p.mutedSurface,
      onSurfaceVariant: p.secondary,
      outline: p.line,
      outlineVariant: p.line,
      error: p.red,
      onError: p.card,
      errorContainer: p.redSoft,
      onErrorContainer: p.historyHigh,
      shadow: OrangePalette.qrInk,
      scrim: p.dialogScrim,
      inverseSurface: p.ink,
      onInverseSurface: p.card,
      inversePrimary: p.accentSoft,
      surfaceTint: OrangePalette.transparent,
    );
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colors,
      fontFamily: 'packages/design_system/Manrope',
    );
    return base.copyWith(
      extensions: [p],
      scaffoldBackgroundColor: p.paper,
      textTheme: base.textTheme
          .apply(bodyColor: p.ink, displayColor: p.ink)
          .copyWith(
            bodyMedium: base.textTheme.bodyMedium!.copyWith(
              fontSize: 14,
              height: 1.5,
              color: p.ink,
            ),
            bodyLarge: base.textTheme.bodyLarge!.copyWith(
              fontSize: 14,
              height: 1.5,
              color: p.secondary,
            ),
            titleLarge: base.textTheme.titleLarge!.copyWith(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: p.ink,
            ),
            titleMedium: base.textTheme.titleMedium!.copyWith(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: p.ink,
            ),
          ),
      appBarTheme: AppBarTheme(
        backgroundColor: p.appBarSurface,
        foregroundColor: p.ink,
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerTheme: DividerThemeData(color: p.line, space: 1, thickness: 1),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.accent,
          foregroundColor: colors.onPrimary,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
          textStyle: const TextStyle(
            fontFamily: 'packages/design_system/Manrope',
            fontSize: 12,
            height: 1.25,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.ink,
          backgroundColor: p.card,
          side: BorderSide(color: p.line),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          minimumSize: const Size(0, 36),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
          textStyle: const TextStyle(
            fontFamily: 'packages/design_system/Manrope',
            fontSize: 12,
            height: 1.25,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.accent,
          textStyle: const TextStyle(
            fontFamily: 'packages/design_system/Manrope',
            fontSize: 12,
            height: 1.25,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.card,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: p.accent),
        ),
        hintStyle: TextStyle(color: p.muted, fontSize: 13),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.card,
        barrierColor: p.dialogScrim,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.card,
        modalBarrierColor: p.dialogScrim,
        showDragHandle: true,
      ),
    );
  }
}
