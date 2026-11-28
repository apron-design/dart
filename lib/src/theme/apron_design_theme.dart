import 'package:flutter/material.dart';

/// Apron Design color tokens, ported from the React design system.
abstract final class ApronColors {
  static const primary50 = Color(0xFFF8F8F8);
  static const primary100 = Color(0xFFE8E8E8);
  static const primary200 = Color(0xFFC8C8C8);
  static const primary300 = Color(0xFF999999);
  static const primary400 = Color(0xFF666666);
  static const primary500 = Color(0xFF393939);
  static const primary600 = Color(0xFF2B2B2B);
  static const primary700 = Color(0xFF1D1D1D);
  static const primary900 = Color(0xFF000000);

  static const secondary50 = Color(0xFFF0F7FE);
  static const secondary100 = Color(0xFFDBE9FC);
  static const secondary200 = Color(0xFFB8D4F8);
  static const secondary300 = Color(0xFF8FBEF3);
  static const secondary400 = Color(0xFF6DAEEF);
  static const secondary500 = Color(0xFF4C9EEA);
  static const secondary600 = Color(0xFF3182CE);
  static const secondary700 = Color(0xFF2468AC);

  static const neutral50 = Color(0xFFFAFAFA);
  static const neutral100 = Color(0xFFF4F4F5);
  static const neutral200 = Color(0xFFE4E4E7);
  static const neutral300 = Color(0xFFD4D4D8);
  static const neutral400 = Color(0xFFA1A1AA);
  static const neutral500 = Color(0xFF71717A);
  static const neutral600 = Color(0xFF52525B);
  static const neutral700 = Color(0xFF3F3F46);
  static const neutral800 = Color(0xFF27272A);
  static const neutral900 = Color(0xFF18181B);

  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);
  static const errorHover = Color(0xFFC11717);
  static const errorActive = Color(0xFFA31212);
  static const info = Color(0xFF06B6D4);
}

/// Theme tokens used by Apron Design widgets.
///
/// Add an instance to [ThemeData.extensions] to configure the whole app:
///
/// ```dart
/// MaterialApp(
///   theme: ThemeData(extensions: const [ApronDesignTheme.light]),
///   darkTheme: ThemeData(extensions: const [ApronDesignTheme.dark]),
/// );
/// ```
@immutable
class ApronDesignTheme extends ThemeExtension<ApronDesignTheme> {
  const ApronDesignTheme({
    required this.brightness,
    required this.primary,
    required this.primaryHover,
    required this.primaryActive,
    required this.primaryForeground,
    required this.secondary,
    required this.secondaryHover,
    required this.secondaryActive,
    required this.text,
    required this.textSecondary,
    required this.textDisabled,
    required this.background,
    required this.backgroundSecondary,
    required this.backgroundElevated,
    required this.border,
    required this.borderHover,
    required this.disabledBackground,
    required this.disabledBorder,
    required this.textButtonBackground,
    required this.textButtonHover,
    required this.textButtonActive,
    required this.danger,
    required this.dangerHover,
    required this.dangerActive,
  });

  /// Light theme matching Apron React's default palette.
  static const light = ApronDesignTheme(
    brightness: Brightness.light,
    primary: ApronColors.primary500,
    primaryHover: ApronColors.primary600,
    primaryActive: ApronColors.primary700,
    primaryForeground: Colors.white,
    secondary: ApronColors.secondary500,
    secondaryHover: ApronColors.secondary600,
    secondaryActive: ApronColors.secondary700,
    text: ApronColors.neutral900,
    textSecondary: ApronColors.neutral600,
    textDisabled: ApronColors.neutral400,
    background: Colors.white,
    backgroundSecondary: ApronColors.neutral50,
    backgroundElevated: Colors.white,
    border: ApronColors.neutral200,
    borderHover: ApronColors.neutral300,
    disabledBackground: ApronColors.neutral100,
    disabledBorder: ApronColors.neutral300,
    textButtonBackground: Colors.white,
    textButtonHover: ApronColors.primary100,
    textButtonActive: ApronColors.primary200,
    danger: ApronColors.error,
    dangerHover: ApronColors.errorHover,
    dangerActive: ApronColors.errorActive,
  );

  /// Dark theme matching Apron React's manual dark-mode palette.
  static const dark = ApronDesignTheme(
    brightness: Brightness.dark,
    primary: ApronColors.primary200,
    primaryHover: ApronColors.primary100,
    primaryActive: ApronColors.primary50,
    primaryForeground: ApronColors.primary900,
    secondary: ApronColors.secondary400,
    secondaryHover: ApronColors.secondary300,
    secondaryActive: ApronColors.secondary200,
    text: ApronColors.neutral100,
    textSecondary: ApronColors.neutral400,
    textDisabled: ApronColors.neutral600,
    background: ApronColors.primary500,
    backgroundSecondary: ApronColors.neutral800,
    backgroundElevated: ApronColors.neutral800,
    border: ApronColors.neutral700,
    borderHover: ApronColors.neutral600,
    disabledBackground: ApronColors.neutral800,
    disabledBorder: ApronColors.neutral700,
    textButtonBackground: ApronColors.neutral800,
    textButtonHover: ApronColors.neutral700,
    textButtonActive: ApronColors.neutral600,
    danger: ApronColors.error,
    dangerHover: ApronColors.errorHover,
    dangerActive: ApronColors.errorActive,
  );

  /// Resolves the Apron theme from the nearest [Theme] or the ambient brightness.
  static ApronDesignTheme of(BuildContext context) {
    final theme = Theme.of(context);
    return theme.extension<ApronDesignTheme>() ??
        (theme.brightness == Brightness.dark ? dark : light);
  }

  final Brightness brightness;
  final Color primary;
  final Color primaryHover;
  final Color primaryActive;
  final Color primaryForeground;
  final Color secondary;
  final Color secondaryHover;
  final Color secondaryActive;
  final Color text;
  final Color textSecondary;
  final Color textDisabled;
  final Color background;
  final Color backgroundSecondary;
  final Color backgroundElevated;
  final Color border;
  final Color borderHover;
  final Color disabledBackground;
  final Color disabledBorder;
  final Color textButtonBackground;
  final Color textButtonHover;
  final Color textButtonActive;
  final Color danger;
  final Color dangerHover;
  final Color dangerActive;

  @override
  ApronDesignTheme copyWith({
    Brightness? brightness,
    Color? primary,
    Color? primaryHover,
    Color? primaryActive,
    Color? primaryForeground,
    Color? secondary,
    Color? secondaryHover,
    Color? secondaryActive,
    Color? text,
    Color? textSecondary,
    Color? textDisabled,
    Color? background,
    Color? backgroundSecondary,
    Color? backgroundElevated,
    Color? border,
    Color? borderHover,
    Color? disabledBackground,
    Color? disabledBorder,
    Color? textButtonBackground,
    Color? textButtonHover,
    Color? textButtonActive,
    Color? danger,
    Color? dangerHover,
    Color? dangerActive,
  }) =>
      ApronDesignTheme(
        brightness: brightness ?? this.brightness,
        primary: primary ?? this.primary,
        primaryHover: primaryHover ?? this.primaryHover,
        primaryActive: primaryActive ?? this.primaryActive,
        primaryForeground: primaryForeground ?? this.primaryForeground,
        secondary: secondary ?? this.secondary,
        secondaryHover: secondaryHover ?? this.secondaryHover,
        secondaryActive: secondaryActive ?? this.secondaryActive,
        text: text ?? this.text,
        textSecondary: textSecondary ?? this.textSecondary,
        textDisabled: textDisabled ?? this.textDisabled,
        background: background ?? this.background,
        backgroundSecondary: backgroundSecondary ?? this.backgroundSecondary,
        backgroundElevated: backgroundElevated ?? this.backgroundElevated,
        border: border ?? this.border,
        borderHover: borderHover ?? this.borderHover,
        disabledBackground: disabledBackground ?? this.disabledBackground,
        disabledBorder: disabledBorder ?? this.disabledBorder,
        textButtonBackground: textButtonBackground ?? this.textButtonBackground,
        textButtonHover: textButtonHover ?? this.textButtonHover,
        textButtonActive: textButtonActive ?? this.textButtonActive,
        danger: danger ?? this.danger,
        dangerHover: dangerHover ?? this.dangerHover,
        dangerActive: dangerActive ?? this.dangerActive,
      );

  @override
  ApronDesignTheme lerp(ThemeExtension<ApronDesignTheme>? other, double t) {
    if (other is! ApronDesignTheme) return this;
    return ApronDesignTheme(
      brightness: t < 0.5 ? brightness : other.brightness,
      primary: Color.lerp(primary, other.primary, t)!,
      primaryHover: Color.lerp(primaryHover, other.primaryHover, t)!,
      primaryActive: Color.lerp(primaryActive, other.primaryActive, t)!,
      primaryForeground: Color.lerp(
        primaryForeground,
        other.primaryForeground,
        t,
      )!,
      secondary: Color.lerp(secondary, other.secondary, t)!,
      secondaryHover: Color.lerp(secondaryHover, other.secondaryHover, t)!,
      secondaryActive: Color.lerp(secondaryActive, other.secondaryActive, t)!,
      text: Color.lerp(text, other.text, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      textDisabled: Color.lerp(textDisabled, other.textDisabled, t)!,
      background: Color.lerp(background, other.background, t)!,
      backgroundSecondary: Color.lerp(
        backgroundSecondary,
        other.backgroundSecondary,
        t,
      )!,
      backgroundElevated: Color.lerp(
        backgroundElevated,
        other.backgroundElevated,
        t,
      )!,
      border: Color.lerp(border, other.border, t)!,
      borderHover: Color.lerp(borderHover, other.borderHover, t)!,
      disabledBackground: Color.lerp(
        disabledBackground,
        other.disabledBackground,
        t,
      )!,
      disabledBorder: Color.lerp(disabledBorder, other.disabledBorder, t)!,
      textButtonBackground: Color.lerp(
        textButtonBackground,
        other.textButtonBackground,
        t,
      )!,
      textButtonHover: Color.lerp(textButtonHover, other.textButtonHover, t)!,
      textButtonActive: Color.lerp(
        textButtonActive,
        other.textButtonActive,
        t,
      )!,
      danger: Color.lerp(danger, other.danger, t)!,
      dangerHover: Color.lerp(dangerHover, other.dangerHover, t)!,
      dangerActive: Color.lerp(dangerActive, other.dangerActive, t)!,
    );
  }
}
