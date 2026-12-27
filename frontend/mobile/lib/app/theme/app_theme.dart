import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

abstract final class AppTheme {
  static final light = _build(
    const ColorScheme.light(
      primary: Color(0xFF006B54),
      onPrimary: Colors.white,
      primaryContainer: Color(0xFFE5F5EF),
      onPrimaryContainer: Color(0xFF004D3D),
      secondary: Color(0xFFFF8A00),
      onSecondary: Color(0xFF151B1A),
      secondaryContainer: Color(0xFFE5F5EF),
      onSecondaryContainer: Color(0xFF004D3D),
      surface: Colors.white,
      onSurface: Color(0xFF151B1A),
      surfaceContainerLowest: Color(0xFFF8FAF9),
      surfaceContainerHighest: Color(0xFFEFF3F1),
      outline: Color(0xFFB9C3C0),
      outlineVariant: Color(0xFFE5EAE8),
      error: Color(0xFFC92A39),
      onError: Colors.white,
    ),
    AppColors.light,
  );

  static final dark = _build(
    const ColorScheme.dark(
      primary: Color(0xFF4FC3A1),
      onPrimary: Color(0xFF00281F),
      primaryContainer: Color(0xFF12382F),
      onPrimaryContainer: Color(0xFFB9EFDD),
      secondary: Color(0xFFFFA23A),
      onSecondary: Color(0xFF2B1700),
      secondaryContainer: Color(0xFF12382F),
      onSecondaryContainer: Color(0xFFB9EFDD),
      surface: Color(0xFF18211F),
      onSurface: Color(0xFFEAF0EE),
      surfaceContainerLowest: Color(0xFF101715),
      surfaceContainerHighest: Color(0xFF24302D),
      outline: Color(0xFF52605C),
      outlineVariant: Color(0xFF2B3734),
      error: Color(0xFFFF8A94),
      onError: Color(0xFF3B0509),
    ),
    AppColors.dark,
  );

  static ThemeData _build(ColorScheme scheme, AppColors colors) {
    final text = _text(scheme.onSurface, colors.textSecondary);
    final buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm + 2));
    OutlineInputBorder field(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(Radii.sm + 2),
      borderSide: BorderSide(color: c, width: w),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: 'Manrope',
      textTheme: text,
      scaffoldBackgroundColor: scheme.surfaceContainerLowest,
      extensions: [colors],
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarThemeData(
        backgroundColor: scheme.surfaceContainerLowest,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 52), shape: buttonShape, textStyle: text.titleMedium),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 52),
          shape: buttonShape,
          side: BorderSide(color: scheme.outline),
          textStyle: text.titleMedium,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48), textStyle: text.titleSmall),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: Gap.lg, vertical: 15),
        border: field(colors.border),
        enabledBorder: field(colors.border),
        focusedBorder: field(scheme.primary, 1.6),
        errorBorder: field(scheme.error),
        focusedErrorBorder: field(scheme.error, 1.6),
        hintStyle: text.bodyLarge?.copyWith(color: colors.textSecondary),
        errorMaxLines: 3,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surface,
        selectedColor: scheme.primary,
        side: BorderSide(color: colors.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm)),
        // FilterChip yalnızca labelStyle okur; seçili metin rengi bu yüzden duruma bağlıdır.
        labelStyle: text.labelLarge?.copyWith(
          color: WidgetStateColor.resolveWith(
            (s) => s.contains(WidgetState.selected) ? scheme.onPrimary : scheme.onSurface,
          ),
        ),
        secondaryLabelStyle: text.labelLarge?.copyWith(color: scheme.onPrimary),
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
      ),
      cardTheme: CardThemeData(
        color: scheme.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Radii.md),
          side: BorderSide(color: colors.border),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.lg))),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colors.primaryLight,
        height: 68,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (s) => text.labelMedium?.copyWith(
            color: s.contains(WidgetState.selected) ? scheme.primary : colors.textSecondary,
            fontWeight: s.contains(WidgetState.selected) ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (s) => IconThemeData(color: s.contains(WidgetState.selected) ? scheme.primary : colors.textSecondary),
        ),
      ),
      dividerTheme: DividerThemeData(color: colors.border, space: 1, thickness: 1),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Radii.sm)),
      ),
      listTileTheme: ListTileThemeData(
        titleTextStyle: text.titleSmall,
        subtitleTextStyle: text.bodySmall,
        iconColor: colors.textSecondary,
      ),
    );
  }

  static TextTheme _text(Color primary, Color secondary) {
    TextStyle s(double size, FontWeight w, double height, [Color? c, double spacing = 0]) => TextStyle(
      fontFamily: 'Manrope',
      fontSize: size,
      fontWeight: w,
      height: height,
      letterSpacing: spacing,
      color: c ?? primary,
    );
    return TextTheme(
      displaySmall: s(30, FontWeight.w800, 1.2, null, -0.6),
      headlineMedium: s(25, FontWeight.w800, 1.25, null, -0.5),
      headlineSmall: s(21, FontWeight.w800, 1.3, null, -0.3),
      titleLarge: s(18, FontWeight.w700, 1.35, null, -0.2),
      titleMedium: s(16, FontWeight.w700, 1.35),
      titleSmall: s(14.5, FontWeight.w700, 1.35),
      bodyLarge: s(15.5, FontWeight.w500, 1.5),
      bodyMedium: s(14.5, FontWeight.w500, 1.5),
      bodySmall: s(13, FontWeight.w500, 1.45, secondary),
      labelLarge: s(13.5, FontWeight.w600, 1.3),
      labelMedium: s(12.5, FontWeight.w600, 1.3),
      labelSmall: s(11.5, FontWeight.w600, 1.3, secondary),
    );
  }
}
