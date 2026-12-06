part of '../usayd_typography.dart';

/// Bundled OFL families (see `pubspec.yaml`). Each Unicode subset is its own
/// family, chained with [TextStyle.fontFamilyFallback].
abstract final class UsaydFonts {
  /// Headings, titles and button labels: Alexandria, a geometric Arabic and
  /// Latin sans with heavy weights (500–800) for confident, friendly titles.
  static const display = 'Alexandria';

  /// UI and body text: IBM Plex Sans Arabic (Arabic and Latin in one file,
  /// 400–700), calm and very legible at small sizes.
  static const textArabic = 'IBMPlexSansArabic';
  static const textLatin = 'IBMPlexSansArabic';

  /// Handwritten accent (Ruqʿah) for short kickers above headings, such as
  /// a greeting. Never for body copy, numbers or anything longer than a line.
  static const hand = 'ArefRuqaa';

  /// Reserved for licensed Quran text (O-06) — never UI copy.
  static const quran = 'AmiriQuran';

  static const displayFallback = [textArabic, 'IBMPlexSansLatinExt'];
  static const textArabicFallback = [
    'IBMPlexSansArabicLatin',
    'IBMPlexSansLatinExt',
  ];
  static const textLatinFallback = ['IBMPlexSans', 'IBMPlexSansLatinExt'];
  static const handFallback = [display, textArabic];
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

TextStyle _hand(double size, double line) => _style(
  UsaydFonts.hand,
  UsaydFonts.handFallback,
  FontWeight.w700,
  size,
  line,
);

TextStyle _quran(double size, double line) => _style(
  UsaydFonts.quran,
  UsaydFonts.quranFallback,
  FontWeight.w400,
  size,
  line,
);
