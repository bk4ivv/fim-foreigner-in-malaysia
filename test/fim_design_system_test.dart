import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:expat_status_checker/fim_design_system.dart';

void main() {
  group('FIM Atlas typography', () {
    const expectedFamilies = <String, String>{
      'english': 'Inter',
      'bangla': 'Noto Sans Bengali',
      'malay': 'Inter',
      'indonesian': 'Inter',
      'tamil': 'Noto Sans Tamil',
      'urdu': 'Noto Nastaliq Urdu',
      'hindi': 'Noto Sans Devanagari',
      'nepali': 'Noto Sans Devanagari',
      'burmese': 'Noto Sans Myanmar',
      'thai': 'Noto Sans Thai',
      'khmer': 'Noto Sans Khmer',
      'filipino': 'Inter',
      'chinese': 'Noto Sans SC',
      'vietnamese': 'Inter',
      'sinhala': 'Noto Sans Sinhala',
      'korean': 'Noto Sans KR',
      'japanese': 'Noto Sans JP',
      'german': 'Inter',
      'french': 'Inter',
      'spanish': 'Inter',
      'arabic': 'Noto Sans Arabic',
      'russian': 'Inter',
    };

    test('maps every supported language to its intended font family', () {
      for (final entry in expectedFamilies.entries) {
        expect(
          FimTypography.fontFamilyForLanguage(entry.key),
          entry.value,
          reason: 'Unexpected typography for ${entry.key}',
        );
      }
      expect(expectedFamilies.length, 22);
    });

    test('falls back to Inter for an unknown language', () {
      expect(FimTypography.fontFamilyForLanguage('unknown'), 'Inter');
    });
  });

  group('FIM Atlas palette', () {
    test('uses the shared slate and teal brand colors', () {
      expect(AppPalette.primary, const Color(0xFF153047));
      expect(AppPalette.evergreen, const Color(0xFF117C72));
      expect(AppPalette.gold, const Color(0xFFC3A46A));
    });
  });
}
