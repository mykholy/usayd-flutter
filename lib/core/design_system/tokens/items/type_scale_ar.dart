part of '../usayd_typography.dart';

TextStyle _arDisplay(FontWeight w, double size, double line) =>
    _style(UsaydFonts.display, UsaydFonts.displayFallback, w, size, line);

TextStyle _arText(FontWeight w, double size, double line) =>
    _style(UsaydFonts.textArabic, UsaydFonts.textArabicFallback, w, size, line);

// Amiri (Naskh) has tall ascenders/descenders and stacked harakat, so display
// lines get ~1.6 line-height (Kufi used ~1.25); it also reads optically
// smaller, hence h2 28 instead of 26.
final _arabicScale = UsaydTypography(
  displayXL: _arDisplay(FontWeight.w700, 56, 88),
  displayL: _arDisplay(FontWeight.w700, 44, 70),
  h1: _arDisplay(FontWeight.w700, 36, 58),
  h2: _arDisplay(FontWeight.w700, 28, 46),
  h3: _arText(FontWeight.w600, 20, 32),
  title: _arText(FontWeight.w600, 17, 28),
  bodyL: _arText(FontWeight.w400, 19, 33),
  body: _arText(FontWeight.w400, 17, 30),
  bodyS: _arText(FontWeight.w400, 14, 24),
  caption: _arText(FontWeight.w400, 12, 20),
  label: _arText(FontWeight.w500, 15, 24),
  labelS: _arText(FontWeight.w500, 13, 20),
  // Figures stay on the sans for dependable tabular alignment.
  numeric: _arText(
    FontWeight.w600,
    32,
    40,
  ).copyWith(fontFeatures: UsaydFonts.tabular),
  quranReaderL: _quran(28, 60),
  quranReaderM: _quran(24, 52),
  quranInline: _quran(20, 40),
);
