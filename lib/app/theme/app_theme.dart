import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// TravelSplit Material 3 themes — sky/ocean vacation palette.
abstract final class AppTheme {
  /// Ocean blue seed (freedom / travel).
  static const Color _seed = Color(0xFF0284C7);

  static const Color softSky = Color(0xFFF0F9FF);
  static const Color ocean = Color(0xFF0369A1);

  static String get _fontFamily =>
      GoogleFonts.plusJakartaSans().fontFamily ?? 'Roboto';

  static ThemeData light() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.light,
      primary: ocean,
      surface: softSky,
    );
    return _base(colorScheme, Brightness.light);
  }

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: Brightness.dark,
    );
    return _base(colorScheme, Brightness.dark);
  }

  static TextTheme _textTheme(Brightness brightness) {
    // Plus Jakarta Sans: clear, modern, readable on phones of all sizes.
    final base = ThemeData(brightness: brightness).textTheme;
    final onSurface = brightness == Brightness.light
        ? const Color(0xFF0F172A)
        : const Color(0xFFF8FAFC);
    final muted = brightness == Brightness.light
        ? const Color(0xFF475569)
        : const Color(0xFFCBD5E1);

    TextStyle? withFont(TextStyle? style, {Color? color, FontWeight? weight}) {
      if (style == null) return null;
      return style.copyWith(
        fontFamily: _fontFamily,
        color: color ?? style.color,
        fontWeight: weight ?? style.fontWeight,
        height: style.height ?? 1.35,
      );
    }

    return TextTheme(
      displayLarge: withFont(base.displayLarge, color: onSurface, weight: FontWeight.w700),
      displayMedium: withFont(base.displayMedium, color: onSurface, weight: FontWeight.w700),
      displaySmall: withFont(base.displaySmall, color: onSurface, weight: FontWeight.w700),
      headlineLarge: withFont(base.headlineLarge, color: onSurface, weight: FontWeight.w700),
      headlineMedium: withFont(base.headlineMedium, color: onSurface, weight: FontWeight.w700),
      headlineSmall: withFont(base.headlineSmall, color: onSurface, weight: FontWeight.w700),
      titleLarge: withFont(base.titleLarge, color: onSurface, weight: FontWeight.w700),
      titleMedium: withFont(base.titleMedium, color: onSurface, weight: FontWeight.w700),
      titleSmall: withFont(base.titleSmall, color: onSurface, weight: FontWeight.w700),
      bodyLarge: withFont(base.bodyLarge, color: onSurface, weight: FontWeight.w500),
      bodyMedium: withFont(base.bodyMedium, color: muted, weight: FontWeight.w500),
      bodySmall: withFont(base.bodySmall, color: muted, weight: FontWeight.w500),
      labelLarge: withFont(base.labelLarge, color: onSurface, weight: FontWeight.w600),
      labelMedium: withFont(base.labelMedium, color: onSurface, weight: FontWeight.w600),
      labelSmall: withFont(base.labelSmall, color: muted, weight: FontWeight.w600),
    );
  }

  static ThemeData _base(ColorScheme colorScheme, Brightness brightness) {
    final isLight = brightness == Brightness.light;
    final fill = isLight ? Colors.white : colorScheme.surfaceContainerHighest;
    final radius = BorderRadius.circular(14);
    final outline = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: colorScheme.outlineVariant),
    );
    final focused = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
    );
    final textTheme = _textTheme(brightness);

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      fontFamily: _fontFamily,
      textTheme: textTheme,
      primaryTextTheme: textTheme,
      scaffoldBackgroundColor: isLight ? softSky : colorScheme.surface,
      visualDensity: VisualDensity.standard,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: isLight ? Colors.white : colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        color: isLight ? Colors.white : colorScheme.surfaceContainerHighest,
        elevation: 0,
        margin: const EdgeInsets.symmetric(vertical: 6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: colorScheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        backgroundColor: isLight ? Colors.white : colorScheme.surface,
        indicatorColor: colorScheme.primaryContainer,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        extendedPadding: const EdgeInsets.symmetric(horizontal: 20),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: fill,
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: outline,
        enabledBorder: outline,
        focusedBorder: focused,
        errorBorder: outline.copyWith(
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: focused.copyWith(
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: fill,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: outline,
          enabledBorder: outline,
          focusedBorder: focused,
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          visualDensity: VisualDensity.standard,
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        minVerticalPadding: 10,
      ),
    );
  }
}
