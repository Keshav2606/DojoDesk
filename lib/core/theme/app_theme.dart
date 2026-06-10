import 'package:flutter/material.dart';

@immutable
class DojoColors extends ThemeExtension<DojoColors> {
  const DojoColors({
    required this.ivory,
    required this.saffron,
    required this.crimson,
    required this.wood,
    required this.ink,
    required this.paid,
    required this.warning,
  });

  final Color ivory;
  final Color saffron;
  final Color crimson;
  final Color wood;
  final Color ink;
  final Color paid;
  final Color warning;

  @override
  DojoColors copyWith({
    Color? ivory,
    Color? saffron,
    Color? crimson,
    Color? wood,
    Color? ink,
    Color? paid,
    Color? warning,
  }) {
    return DojoColors(
      ivory: ivory ?? this.ivory,
      saffron: saffron ?? this.saffron,
      crimson: crimson ?? this.crimson,
      wood: wood ?? this.wood,
      ink: ink ?? this.ink,
      paid: paid ?? this.paid,
      warning: warning ?? this.warning,
    );
  }

  @override
  DojoColors lerp(ThemeExtension<DojoColors>? other, double t) {
    if (other is! DojoColors) return this;
    return DojoColors(
      ivory: Color.lerp(ivory, other.ivory, t)!,
      saffron: Color.lerp(saffron, other.saffron, t)!,
      crimson: Color.lerp(crimson, other.crimson, t)!,
      wood: Color.lerp(wood, other.wood, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      paid: Color.lerp(paid, other.paid, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
    );
  }
}

@immutable
class DojoTypography extends ThemeExtension<DojoTypography> {
  const DojoTypography({
    required this.screenTitle,
    required this.screenSubtitle,
    required this.cardTitle,
    required this.cardMeta,
    required this.badge,
    required this.control,
  });

  final TextStyle screenTitle;
  final TextStyle screenSubtitle;
  final TextStyle cardTitle;
  final TextStyle cardMeta;
  final TextStyle badge;
  final TextStyle control;

  @override
  DojoTypography copyWith({
    TextStyle? screenTitle,
    TextStyle? screenSubtitle,
    TextStyle? cardTitle,
    TextStyle? cardMeta,
    TextStyle? badge,
    TextStyle? control,
  }) {
    return DojoTypography(
      screenTitle: screenTitle ?? this.screenTitle,
      screenSubtitle: screenSubtitle ?? this.screenSubtitle,
      cardTitle: cardTitle ?? this.cardTitle,
      cardMeta: cardMeta ?? this.cardMeta,
      badge: badge ?? this.badge,
      control: control ?? this.control,
    );
  }

  @override
  DojoTypography lerp(ThemeExtension<DojoTypography>? other, double t) {
    if (other is! DojoTypography) return this;
    return DojoTypography(
      screenTitle: TextStyle.lerp(screenTitle, other.screenTitle, t)!,
      screenSubtitle: TextStyle.lerp(screenSubtitle, other.screenSubtitle, t)!,
      cardTitle: TextStyle.lerp(cardTitle, other.cardTitle, t)!,
      cardMeta: TextStyle.lerp(cardMeta, other.cardMeta, t)!,
      badge: TextStyle.lerp(badge, other.badge, t)!,
      control: TextStyle.lerp(control, other.control, t)!,
    );
  }
}

class AppTheme {
  static const _ivory = Color(0xFFFAF4E8);
  static const _paper = Color(0xFFFFFBF4);
  static const _ink = Color(0xFF181716);
  static const _charcoal = Color(0xFF24211F);
  static const _crimson = Color(0xFF9E1B22);
  static const _saffron = Color(0xFFD4942A);
  static const _wood = Color(0xFF6D4631);
  static const _paid = Color(0xFF2F7D51);
  static const _warning = Color(0xFFB7791F);

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _crimson,
      brightness: Brightness.light,
      primary: _charcoal,
      secondary: _crimson,
      tertiary: _saffron,
      surface: _paper,
      error: const Color(0xFFB42318),
    );
    return _theme(colorScheme, _paper, _ink);
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _crimson,
      brightness: Brightness.dark,
      primary: _ivory,
      secondary: const Color(0xFFE05252),
      tertiary: _saffron,
      surface: const Color(0xFF211F1D),
      error: const Color(0xFFFFB4AB),
    );
    return _theme(colorScheme, const Color(0xFF151412), _ivory);
  }

  static ThemeData _theme(
    ColorScheme colorScheme,
    Color scaffold,
    Color textColor,
  ) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffold,
      fontFamily: 'Roboto',
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      extensions: const [
        DojoColors(
          ivory: _ivory,
          saffron: _saffron,
          crimson: _crimson,
          wood: _wood,
          ink: _ink,
          paid: _paid,
          warning: _warning,
        ),
        DojoTypography(
          screenTitle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
            height: 1.08,
          ),
          screenSubtitle: TextStyle(
            fontSize: 12.8,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
          cardTitle: TextStyle(
            fontSize: 15.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
          cardMeta: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w800,
            letterSpacing: 0,
          ),
          badge: TextStyle(
            fontSize: 11.2,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
          control: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 0,
          ),
        ),
      ],
    );

    return base.copyWith(
      textTheme: base.textTheme
          .apply(
            bodyColor: textColor,
            displayColor: textColor,
            fontFamily: 'Roboto',
          )
          .copyWith(
            displaySmall: base.textTheme.displaySmall?.copyWith(
              fontSize: 30,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
            headlineMedium: base.textTheme.headlineMedium?.copyWith(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              letterSpacing: 0,
            ),
            headlineLarge: base.textTheme.headlineLarge?.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
            headlineSmall: base.textTheme.headlineSmall?.copyWith(
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
            titleLarge: base.textTheme.titleLarge?.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: 0,
            ),
            titleMedium: base.textTheme.titleMedium?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
            titleSmall: base.textTheme.titleSmall?.copyWith(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
            bodyMedium: base.textTheme.bodyMedium?.copyWith(
              fontSize: 13,
              letterSpacing: 0,
            ),
            bodySmall: base.textTheme.bodySmall?.copyWith(
              fontSize: 11.5,
              letterSpacing: 0,
            ),
            labelLarge: base.textTheme.labelLarge?.copyWith(
              fontSize: 12.8,
              fontWeight: FontWeight.w700,
              letterSpacing: 0,
            ),
            labelMedium: base.textTheme.labelMedium?.copyWith(
              fontSize: 11.5,
              letterSpacing: 0,
            ),
            labelSmall: base.textTheme.labelSmall?.copyWith(
              fontSize: 10.5,
              letterSpacing: 0,
            ),
          ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: colorScheme.surface,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.38),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(44, 42),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(44, 42),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        labelStyle: const TextStyle(fontWeight: FontWeight.w700),
      ),
      navigationBarTheme: NavigationBarThemeData(
        indicatorColor: colorScheme.secondaryContainer,
        labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
