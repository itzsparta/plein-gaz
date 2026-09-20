import 'package:flutter/material.dart';

// Named accent colors — single source of truth for the brand palette.
const kBlue = Color(0xFF3B82F6);
const kGreen = Color(0xFF10B981);
const kAmber = Color(0xFFF59E0B);
const kRed = Color(0xFFEF4444);
const kPurple = Color(0xFFD946EF);
const kCyan = Color(0xFF06B6D4);

/// Theme-aware color helpers.
///
/// Usage in widgets: `context.bg`, `context.card`, `context.txt`, …
/// Keeps the app's dark palette identical to before while providing
/// a polished matching light palette.
extension AppColors on BuildContext {
  bool get isDark => Theme.of(this).brightness == Brightness.dark;

  // Scaffold / page background
  Color get bg => isDark ? const Color(0xFF0B1020) : const Color(0xFFF8FAFC);

  // Card background (elevated surface)
  Color get card => isDark ? const Color(0xFF111831) : Colors.white;

  // Secondary surface (input fields, inner panels, chips)
  Color get field => isDark ? const Color(0xFF0E1630) : const Color(0xFFF1F5F9);

  // Border / outline color
  Color get border =>
      isDark ? const Color(0xFF1F2A44) : const Color(0xFFE2E8F0);

  // Primary text
  Color get txt => isDark ? Colors.white : const Color(0xFF0F172A);

  // Secondary text (strong)
  Color get txtMuted => isDark ? Colors.white70 : const Color(0xFF475569);

  // Tertiary text (labels)
  Color get txtDim => isDark ? Colors.white54 : const Color(0xFF64748B);

  // Hint / disabled text
  Color get txtFaint => isDark ? Colors.white38 : const Color(0xFF6B7280);

  // Alpha-composes [overlay] over [base] and returns the resulting opaque
  // color. Use this before feeding a semi-transparent background into
  // [readableOn] / [onColor] — those helpers rely on `computeLuminance()`
  // which ignores alpha, so a translucent tint would otherwise be scored
  // against its raw RGB instead of the actual on-screen composition.
  Color composite(Color overlay, Color base) {
    final a = overlay.a;
    if (a >= 1.0) return overlay;
    if (a <= 0.0) return base;
    double mix(double o, double b) => o * a + b * (1 - a);
    return Color.from(
      alpha: 1.0,
      red: mix(overlay.r, base.r),
      green: mix(overlay.g, base.g),
      blue: mix(overlay.b, base.b),
    );
  }

  // Picks a readable foreground color (light/dark) for a given background.
  Color onColor(Color background) {
    const light = Colors.white;
    const dark = Color(0xFF0F172A);
    final lightContrast = _contrastRatio(light, background);
    final darkContrast = _contrastRatio(dark, background);
    return darkContrast >= lightContrast ? dark : light;
  }

  // Keeps `preferred` when possible, otherwise shifts its HSL lightness
  // (darker on light backgrounds, lighter on dark backgrounds) while
  // preserving hue + saturation. This keeps brand colors like the fuel
  // palette recognizable in both themes instead of fading to grey.
  //
  // [minContrast] defaults to WCAG AA body text (4.5). For bold / large
  // labels you can drop to 3.0 (AA Large) to keep more saturation.
  Color readableOn(
    Color preferred,
    Color background, {
    double minContrast = 4.5,
  }) {
    if (_contrastRatio(preferred, background) >= minContrast) {
      return preferred;
    }

    final hsl = HSLColor.fromColor(preferred);
    // If the background is bright, darken; if it's dark, lighten.
    final goingDarker = background.computeLuminance() > 0.5;
    const step = 0.05;
    for (
      double l = hsl.lightness;
      goingDarker ? l > 0 : l < 1;
      l += goingDarker ? -step : step
    ) {
      final candidate = hsl.withLightness(l.clamp(0.0, 1.0)).toColor();
      if (_contrastRatio(candidate, background) >= minContrast) {
        return candidate;
      }
    }
    // Saturation-preserving shift couldn't hit the target contrast
    // (e.g. a pure yellow on white) — fall back to a safe on-color.
    return onColor(background);
  }
}

double _contrastRatio(Color a, Color b) {
  final l1 = a.computeLuminance();
  final l2 = b.computeLuminance();
  final light = l1 > l2 ? l1 : l2;
  final dark = l1 > l2 ? l2 : l1;
  return (light + 0.05) / (dark + 0.05);
}

TextTheme _buildTextTheme(Color onSurface) {
  final muted = onSurface.withValues(alpha: 0.6);
  return TextTheme(
    // Section headers, vehicle names, form labels
    titleMedium: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: onSurface,
    ),
    titleSmall: TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: onSurface,
    ),
    // Body paragraphs, descriptions
    bodyMedium: TextStyle(fontSize: 13, color: onSurface),
    bodySmall: TextStyle(fontSize: 12, color: muted),
    // Badges, tiny labels, footers
    labelSmall: TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: muted,
    ),
  );
}

ThemeData buildDarkTheme() {
  const bg = Color(0xFF0B1020);
  const surface = Color(0xFF111831);
  const onSurface = Colors.white;
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF3B82F6),
      brightness: Brightness.dark,
      surface: surface,
    ),
    textTheme: _buildTextTheme(onSurface),
    appBarTheme: const AppBarTheme(
      backgroundColor: bg,
      foregroundColor: onSurface,
      elevation: 0,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: Color(0xFF1F2A44)),
      ),
    ),
    dividerColor: const Color(0xFF1F2A44),
  );
}

ThemeData buildLightTheme() {
  const bg = Color(0xFFF8FAFC); // slate-50
  const surface = Colors.white;
  const border = Color(0xFFE2E8F0); // slate-200
  const onSurface = Color(0xFF0F172A); // slate-900
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF3B82F6),
      brightness: Brightness.light,
      surface: surface,
      onSurface: onSurface,
    ),
    textTheme: _buildTextTheme(onSurface),
    appBarTheme: const AppBarTheme(
      backgroundColor: surface,
      foregroundColor: onSurface,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    cardTheme: CardThemeData(
      color: surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: border),
      ),
    ),
    dividerColor: border,
    dividerTheme: const DividerThemeData(color: border, space: 1),
  );
}
