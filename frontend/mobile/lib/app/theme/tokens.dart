import 'package:material_ui/material_ui.dart';

/// 4/8 px boşluk ölçeği.
abstract final class Gap {
  static const xs = 4.0, sm = 8.0, md = 12.0, lg = 16.0, xl = 24.0, xxl = 32.0;
  static const page = 20.0;
}

abstract final class Radii {
  static const sm = 12.0, md = 16.0, lg = 20.0;
}

/// ColorScheme'de karşılığı olmayan anlamlı renkler.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primaryDark,
    required this.primaryLight,
    required this.star,
    required this.textSecondary,
    required this.border,
    required this.success,
    required this.warning,
    required this.warningSurface,
  });

  static const light = AppColors(
    primaryDark: Color(0xFF004D3D),
    primaryLight: Color(0xFFE5F5EF),
    star: Color(0xFFFF8A00),
    textSecondary: Color(0xFF5B6764), // #697572'nin AA kontrastına çekilmiş tonu
    border: Color(0xFFE5EAE8),
    success: Color(0xFF127048),
    warning: Color(0xFF8A5200),
    warningSurface: Color(0xFFFFF3DF),
  );

  static const dark = AppColors(
    primaryDark: Color(0xFF9FE3CC),
    primaryLight: Color(0xFF12382F),
    star: Color(0xFFFFA23A),
    textSecondary: Color(0xFFA3B0AC),
    border: Color(0xFF2B3734),
    success: Color(0xFF5CC792),
    warning: Color(0xFFFFC36B),
    warningSurface: Color(0xFF3A2B12),
  );

  final Color primaryDark, primaryLight, star, textSecondary, border, success, warning, warningSurface;

  @override
  AppColors copyWith() => this;
  @override
  AppColors lerp(AppColors? other, double t) => t < 0.5 ? this : (other ?? this);
}

extension ThemeX on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;
  ColorScheme get scheme => Theme.of(this).colorScheme;
  TextTheme get text => Theme.of(this).textTheme;
}
