import 'package:flutter/material.dart';

/// Colores semánticos exportados de la colección Colors de Figma.
@immutable
class GainsPalette extends ThemeExtension<GainsPalette> {
  const GainsPalette({
    required this.background,
    required this.card,
    required this.elevated,
    required this.input,
    required this.text,
    required this.secondary,
    required this.muted,
    required this.border,
    required this.primary,
    required this.gold,
    required this.success,
  });
  final Color background,
      card,
      elevated,
      input,
      text,
      secondary,
      muted,
      border,
      primary,
      gold,
      success;

  static const light = GainsPalette(
    background: Color(0xfff8fafc),
    card: Colors.white,
    elevated: Color(0xfff1f5f9),
    input: Color(0xfff8fafc),
    text: Color(0xff0f172a),
    secondary: Color(0xff475569),
    muted: Color(0xff94a3b8),
    border: Color(0xffe2e8f0),
    primary: Color(0xff2563eb),
    gold: Color(0xffd97706),
    success: Color(0xff059669),
  );
  static const dark = GainsPalette(
    background: Color(0xff080c15),
    card: Color(0xff111827),
    elevated: Color(0xff172033),
    input: Color(0xff1e293b),
    text: Colors.white,
    secondary: Color(0xff94a3b8),
    muted: Color(0xff475569),
    border: Color(0x14ffffff),
    primary: Color(0xff3b82f6),
    gold: Color(0xffffd700),
    success: Color(0xff10b981),
  );

  @override
  GainsPalette copyWith({
    Color? background,
    Color? card,
    Color? elevated,
    Color? input,
    Color? text,
    Color? secondary,
    Color? muted,
    Color? border,
    Color? primary,
    Color? gold,
    Color? success,
  }) => GainsPalette(
    background: background ?? this.background,
    card: card ?? this.card,
    elevated: elevated ?? this.elevated,
    input: input ?? this.input,
    text: text ?? this.text,
    secondary: secondary ?? this.secondary,
    muted: muted ?? this.muted,
    border: border ?? this.border,
    primary: primary ?? this.primary,
    gold: gold ?? this.gold,
    success: success ?? this.success,
  );

  @override
  GainsPalette lerp(covariant GainsPalette? other, double t) {
    if (other == null) return this;
    Color mix(Color a, Color b) => Color.lerp(a, b, t)!;
    return GainsPalette(
      background: mix(background, other.background),
      card: mix(card, other.card),
      elevated: mix(elevated, other.elevated),
      input: mix(input, other.input),
      text: mix(text, other.text),
      secondary: mix(secondary, other.secondary),
      muted: mix(muted, other.muted),
      border: mix(border, other.border),
      primary: mix(primary, other.primary),
      gold: mix(gold, other.gold),
      success: mix(success, other.success),
    );
  }
}

extension GainsThemeContext on BuildContext {
  GainsPalette get gains => Theme.of(this).extension<GainsPalette>()!;
}

/// Alias usados en la primera vista, conservados mientras se migra la interfaz.
abstract final class GainsColors {
  static const background = Color(0xfff8fafc);
  static const primary = Color(0xff2563eb);
  static const text = Color(0xff0f172a);
  static const secondary = Color(0xff475569);
  static const muted = Color(0xff94a3b8);
  static const border = Color(0xffe2e8f0);
  static const gold = Color(0xffd97706);
}

abstract final class GainsTheme {
  static ThemeData make(GainsPalette p, Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: p.primary,
      brightness: brightness,
      surface: p.card,
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      scaffoldBackgroundColor: p.background,
      colorScheme: scheme,
      fontFamily: 'DM Sans',
      extensions: [p],
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 28,
          height: 34 / 28,
          letterSpacing: -1.4,
          fontWeight: FontWeight.w600,
          color: p.text,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          height: 26 / 20,
          fontWeight: FontWeight.w600,
          color: p.text,
        ),
        titleMedium: TextStyle(
          fontSize: 16,
          height: 22 / 16,
          fontWeight: FontWeight.w500,
          color: p.text,
        ),
        bodyMedium: TextStyle(fontSize: 15, height: 20 / 15, color: p.text),
        bodySmall: TextStyle(fontSize: 14, height: 18 / 14, color: p.secondary),
        labelSmall: TextStyle(
          fontSize: 12,
          height: 14 / 12,
          letterSpacing: .6,
          fontWeight: FontWeight.w600,
          color: p.muted,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 52),
          textStyle: const TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  static final light = make(GainsPalette.light, Brightness.light);
  static final dark = make(GainsPalette.dark, Brightness.dark);
}
