part of '../usayd_typography.dart';

/// Bundled OFL families (see `pubspec.yaml`). Each Unicode subset is its own
/// family, chained with [TextStyle.fontFamilyFallback].
abstract final class UsaydFonts {
  /// Headings and display: Amiri, a classical Naskh in the printed-Mushaf
  /// tradition, so titles carry the Quran identity while body copy stays a
  /// highly legible sans. Weights: 400 and 700 (600 resolves to 700).
  static const display = 'Amiri';

  /// UI and body text: Readex Pro — one family for Arabic and Latin, large
  /// x-height and open counters for small sizes and older readers.
  /// IBM Plex stays bundled only as a fallback for rare glyphs.
  static const textArabic = 'ReadexPro';
  static const textLatin = 'ReadexPro';

  /// Reserved for licensed Quran text (O-06) — never UI copy.
  static const quran = 'AmiriQuran';

  static const displayFallback = [textArabic];
  static const textArabicFallback = [
    'IBMPlexSansArabic',
    'IBMPlexSansArabicLatin',
    'IBMPlexSansLatinExt',
  ];
  static const textLatinFallback = [
    'IBMPlexSans',
    'IBMPlexSansLatinExt',
    'IBMPlexSansArabic',
  ];
  static const quranFallback = ['AmiriQuranLatin'];

  static const tabular = [FontFeature.tabularFigures()];
}

TextStyle _style(
  String family,
  List<String> fallback,
  FontWeight weight,
  double size,
  double line,
) => TextStyle(
  fontFamily: family,
  fontFamilyFallback: fallback,
  fontWeight: weight,
  fontSize: size,
  height: line / size,
  leadingDistribution: TextLeadingDistribution.even,
);

TextStyle _quran(double size, double line) => _style(
  UsaydFonts.quran,
  UsaydFonts.quranFallback,
  FontWeight.w400,
  size,
  line,
);
