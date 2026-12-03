part of '../usayd_typography.dart';

TextStyle _enDisplay(FontWeight w, double size, double line) =>
    _style(UsaydFonts.display, UsaydFonts.displayFallback, w, size, line);

TextStyle _enText(FontWeight w, double size, double line) =>
    _style(UsaydFonts.textLatin, UsaydFonts.textLatinFallback, w, size, line);

// Amiri's Latin is a classical book serif; it pairs with the Readex Pro body.
final _englishScale = UsaydTypography(
  displayXL: _enDisplay(FontWeight.w700, 56, 68),
  displayL: _enDisplay(FontWeight.w700, 44, 56),
  h1: _enDisplay(FontWeight.w700, 34, 46),
  h2: _enDisplay(FontWeight.w700, 26, 36),
  h3: _enText(FontWeight.w600, 20, 28),
  title: _enText(FontWeight.w600, 16, 24),
  bodyL: _enText(FontWeight.w400, 18, 30),
  body: _enText(FontWeight.w400, 16, 26),
  bodyS: _enText(FontWeight.w400, 14, 22),
  caption: _enText(FontWeight.w400, 12, 18),
  label: _enText(FontWeight.w500, 14, 20),
  labelS: _enText(FontWeight.w500, 13, 18),
  // Figures stay on the sans for dependable tabular alignment.
  numeric: _enText(
    FontWeight.w600,
    32,
    40,
  ).copyWith(fontFeatures: UsaydFonts.tabular),
  quranReaderL: _quran(28, 60),
  quranReaderM: _quran(24, 52),
  quranInline: _quran(20, 40),
);
