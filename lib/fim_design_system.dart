import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Shared visual tokens for FIM Atlas.
///
/// Keep brand colors independent from the user's nationality and language.
/// National flags and country imagery belong in country-specific content, not
/// in the application's primary navigation or component theme.
abstract final class AppPalette {
  // Brand
  static const primary = Color(0xFF153047); // Midnight Slate
  static const evergreen = Color(0xFF117C72); // Deep Teal
  static const gold = Color(0xFFC3A46A); // Champagne Gold

  // Surfaces and typography
  static const ink = Color(0xFF182B36);
  static const midnight = Color(0xFF0B1820);
  static const midnightBlue = Color(0xFF153047);
  static const paper = Color(0xFFF4F6F5);
  static const mist = Color(0xFFEEF2F1);
  static const surface = Color(0xFFFFFFFF);
  static const outline = Color(0xFFE3E9E8);
  static const muted = Color(0xFF657781);
  static const softGold = Color(0xFFF1E5C9);

  // Semantic colors
  static const success = Color(0xFF23836D);
  static const warning = Color(0xFFC18B3B);
  static const error = Color(0xFFC3545C);

  // Legacy aliases retained to avoid breaking existing components.
  static const flagNavy = primary;
  static const flagRed = error;
  static const flagYellow = gold;
  static const flagWhite = Colors.white;
  static const emerald = evergreen;
  static const civicBlue = primary;
  static const hibiscus = error;
  static const saffron = gold;
}

/// Language-aware typography for all FIM-supported languages.
///
/// Google Fonts caches successfully fetched families on-device. Bengali also
/// keeps its existing bundled Noto Sans Bengali family as an offline fallback.
/// Android's native font fallback remains available for scripts when the
/// device is offline before a Google font has been cached.
abstract final class FimTypography {
  static const _latinLanguages = <String>{
    'english',
    'malay',
    'indonesian',
    'filipino',
    'vietnamese',
    'german',
    'french',
    'spanish',
    'russian',
  };

  static String fontFamilyForLanguage(String? language) {
    final key = language?.toLowerCase() ?? 'english';
    if (_latinLanguages.contains(key)) return 'Inter';

    return switch (key) {
      'bangla' => 'Noto Sans Bengali',
      'tamil' => 'Noto Sans Tamil',
      'urdu' => 'Noto Nastaliq Urdu',
      'hindi' || 'nepali' => 'Noto Sans Devanagari',
      'burmese' => 'Noto Sans Myanmar',
      'thai' => 'Noto Sans Thai',
      'khmer' => 'Noto Sans Khmer',
      'chinese' => 'Noto Sans SC',
      'sinhala' => 'Noto Sans Sinhala',
      'korean' => 'Noto Sans KR',
      'japanese' => 'Noto Sans JP',
      'arabic' => 'Noto Sans Arabic',
      _ => 'Inter',
    };
  }

  static List<String> fallbackFamiliesForLanguage(String? language) {
    final key = language?.toLowerCase() ?? 'english';
    if (key == 'bangla') return const ['NotoSansBengali'];
    return const ['Roboto', 'NotoSansBengali'];
  }

  static TextTheme buildTextTheme(TextTheme base, String? language) {
    final family = fontFamilyForLanguage(language);
    // Trigger the Google Fonts loader/cache. The returned style type in
    // google_fonts 9.x comes from material_ui, so keep Flutter's own
    // TextTheme and apply the resolved family to it directly.
    GoogleFonts.getFont(family);
    final resolved = base.apply(fontFamily: family);
    final isLatin = _latinLanguages.contains(language?.toLowerCase() ?? 'english');
    final lineHeight = switch (language?.toLowerCase()) {
      'urdu' || 'arabic' => 1.65,
      'bangla' || 'tamil' || 'hindi' || 'nepali' || 'sinhala' => 1.5,
      'thai' || 'khmer' || 'burmese' => 1.55,
      _ => 1.42,
    };
    final tracking = isLatin ? -0.45 : 0.0;

    return resolved.copyWith(
      displayLarge: resolved.displayLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: tracking,
        height: lineHeight,
      ),
      displayMedium: resolved.displayMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: tracking,
        height: lineHeight,
      ),
      displaySmall: resolved.displaySmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: tracking,
        height: lineHeight,
      ),
      headlineLarge: resolved.headlineLarge?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: tracking,
        height: lineHeight,
      ),
      headlineMedium: resolved.headlineMedium?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: tracking,
        height: lineHeight,
      ),
      headlineSmall: resolved.headlineSmall?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: tracking,
        height: lineHeight,
      ),
      titleLarge: resolved.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: isLatin ? -0.2 : 0,
        height: lineHeight,
      ),
      titleMedium: resolved.titleMedium?.copyWith(
        fontWeight: FontWeight.w600,
        height: lineHeight,
      ),
      bodyLarge: resolved.bodyLarge?.copyWith(
        fontWeight: FontWeight.w400,
        height: lineHeight,
      ),
      bodyMedium: resolved.bodyMedium?.copyWith(
        fontWeight: FontWeight.w400,
        height: lineHeight,
      ),
      bodySmall: resolved.bodySmall?.copyWith(
        fontWeight: FontWeight.w400,
        height: lineHeight,
      ),
      labelLarge: resolved.labelLarge?.copyWith(
        fontWeight: FontWeight.w600,
        letterSpacing: isLatin ? 0.1 : 0,
      ),
    );
  }
}
