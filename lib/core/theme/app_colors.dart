import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand Core Colors (from CocinAYA logos & landing palette)
  static const Color brandOrange = Color(0xFFD86D29);
  static const Color brandEspresso = Color(0xFF2C1811);
  static const Color brandGreen = Color(0xFF2F7A52);
  static const Color brandGold = Color(0xFFF9C74F);
  static const Color brandCream = Color(0xFFFEF9F3);
  static const Color brandOat = Color(0xFFF6ECE0);
  static const Color brandAlabaster = Color(0xFFF7F7F7);

  // Light Palette (Warm Cream + Herb Green + Chef Orange + Saffron Gold)
  static const Color lightBackground = Color(0xFFFEF9F3);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceVariant = Color(0xFFF6ECE0);
  static const Color lightPrimary = Color(0xFF2F7A52);
  static const Color lightPrimaryDark = Color(0xFF235E3E);
  static const Color lightAccent = Color(0xFFD86D29);
  static const Color lightHighlight = Color(0xFFF9C74F);
  static const Color lightText = Color(0xFF2C1811);
  static const Color lightSecondary = Color(0xFF6B584E);
  static const Color lightBorder = Color(0xFFE7DACB);
  static const Color lightSuccess = Color(0xFF2F7A52);
  static const Color lightError = Color(0xFFD1433E);

  // Dark Palette (Roasted Espresso + Herb Green + Chef Orange + Warm Cream)
  static const Color darkBackground = Color(0xFF16110E);
  static const Color darkSurface = Color(0xFF221A15);
  static const Color darkSurfaceVariant = Color(0xFF2E231C);
  static const Color darkPrimary = Color(0xFF3E9666);
  static const Color darkPrimaryDark = Color(0xFF7CD4A3);
  static const Color darkAccent = Color(0xFFD86D29);
  static const Color darkHighlight = Color(0xFFF9C74F);
  static const Color darkText = Color(0xFFFEF9F3);
  static const Color darkSecondary = Color(0xFFCBBBA9);
  static const Color darkBorder = Color(0xFF3B2E26);
  static const Color darkSuccess = Color(0xFF5DC78D);
  static const Color darkError = Color(0xFFFF7A70);
}

@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.primary,
    required this.primaryDark,
    required this.secondary,
    required this.accent,
    required this.highlight,
    required this.background,
    required this.surface,
    required this.surfaceVariant,
    required this.text,
    required this.border,
    required this.success,
    required this.error,
    required this.brandOrange,
    required this.brandGreen,
    required this.brandGold,
    required this.brandWordmark,
    required this.logoSurface,
  });

  final Color primary;
  final Color primaryDark;
  final Color secondary;
  final Color accent;
  final Color highlight;
  final Color background;
  final Color surface;
  final Color surfaceVariant;
  final Color text;
  final Color border;
  final Color success;
  final Color error;
  final Color brandOrange;
  final Color brandGreen;
  final Color brandGold;
  final Color brandWordmark;
  final Color logoSurface;

  static const AppColorsExtension light = AppColorsExtension(
    primary: AppColors.lightPrimary,
    primaryDark: AppColors.lightPrimaryDark,
    secondary: AppColors.lightSecondary,
    accent: AppColors.lightAccent,
    highlight: AppColors.lightHighlight,
    background: AppColors.lightBackground,
    surface: AppColors.lightSurface,
    surfaceVariant: AppColors.lightSurfaceVariant,
    text: AppColors.lightText,
    border: AppColors.lightBorder,
    success: AppColors.lightSuccess,
    error: AppColors.lightError,
    brandOrange: AppColors.brandOrange,
    brandGreen: AppColors.brandGreen,
    brandGold: AppColors.brandGold,
    brandWordmark: AppColors.brandEspresso,
    logoSurface: AppColors.brandCream,
  );

  static const AppColorsExtension dark = AppColorsExtension(
    primary: AppColors.darkPrimary,
    primaryDark: AppColors.darkPrimaryDark,
    secondary: AppColors.darkSecondary,
    accent: AppColors.darkAccent,
    highlight: AppColors.darkHighlight,
    background: AppColors.darkBackground,
    surface: AppColors.darkSurface,
    surfaceVariant: AppColors.darkSurfaceVariant,
    text: AppColors.darkText,
    border: AppColors.darkBorder,
    success: AppColors.darkSuccess,
    error: AppColors.darkError,
    brandOrange: AppColors.brandOrange,
    brandGreen: AppColors.brandGreen,
    brandGold: AppColors.brandGold,
    brandWordmark: AppColors.darkText,
    logoSurface: AppColors.darkSurface,
  );

  @override
  AppColorsExtension copyWith({
    Color? primary,
    Color? primaryDark,
    Color? secondary,
    Color? accent,
    Color? highlight,
    Color? background,
    Color? surface,
    Color? surfaceVariant,
    Color? text,
    Color? border,
    Color? success,
    Color? error,
    Color? brandOrange,
    Color? brandGreen,
    Color? brandGold,
    Color? brandWordmark,
    Color? logoSurface,
  }) {
    return AppColorsExtension(
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      secondary: secondary ?? this.secondary,
      accent: accent ?? this.accent,
      highlight: highlight ?? this.highlight,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceVariant: surfaceVariant ?? this.surfaceVariant,
      text: text ?? this.text,
      border: border ?? this.border,
      success: success ?? this.success,
      error: error ?? this.error,
      brandOrange: brandOrange ?? this.brandOrange,
      brandGreen: brandGreen ?? this.brandGreen,
      brandGold: brandGold ?? this.brandGold,
      brandWordmark: brandWordmark ?? this.brandWordmark,
      logoSurface: logoSurface ?? this.logoSurface,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t) ?? primaryDark,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      highlight: Color.lerp(highlight, other.highlight, t) ?? highlight,
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceVariant:
          Color.lerp(surfaceVariant, other.surfaceVariant, t) ?? surfaceVariant,
      text: Color.lerp(text, other.text, t) ?? text,
      border: Color.lerp(border, other.border, t) ?? border,
      success: Color.lerp(success, other.success, t) ?? success,
      error: Color.lerp(error, other.error, t) ?? error,
      brandOrange: Color.lerp(brandOrange, other.brandOrange, t) ?? brandOrange,
      brandGreen: Color.lerp(brandGreen, other.brandGreen, t) ?? brandGreen,
      brandGold: Color.lerp(brandGold, other.brandGold, t) ?? brandGold,
      brandWordmark:
          Color.lerp(brandWordmark, other.brandWordmark, t) ?? brandWordmark,
      logoSurface: Color.lerp(logoSurface, other.logoSurface, t) ?? logoSurface,
    );
  }
}

extension AppThemeContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  AppColorsExtension get appColors =>
      Theme.of(this).extension<AppColorsExtension>() ??
      AppColorsExtension.light;
}
