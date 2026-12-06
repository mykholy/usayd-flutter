part of '../usayd_typography.dart';

TextStyle _enDisplay(FontWeight w, double size, double line) =>
    _style(UsaydFonts.display, UsaydFonts.displayFallback, w, size, line);

TextStyle _enText(FontWeight w, double size, double line) =>
    _style(UsaydFonts.textLatin, UsaydFonts.textLatinFallback, w, size, line);

// Alexandria headings over an IBM Plex body, as in Arabic.
final _englishScale = UsaydTypography(
  displayXL: _enDisplay(FontWeight.w800, 48, 58),
  displayL: _enDisplay(FontWeight.w800, 40, 50),
  h1: _enDisplay(FontWeight.w800, 32, 42),
  h2: _enDisplay(FontWeight.w700, 26, 34),
  h3: _enDisplay(FontWeight.w700, 20, 28),
  title: _enDisplay(FontWeight.w600, 16, 24),
  bodyL: _enText(FontWeight.w400, 18, 30),
  body: _enText(FontWeight.w400, 16, 26),
  bodyS: _enText(FontWeight.w400, 14, 22),
  caption: _enText(FontWeight.w400, 12, 18),
  label: _enDisplay(FontWeight.w600, 14, 20),
  labelS: _enText(FontWeight.w600, 13, 18),
  numeric: _enDisplay(
    FontWeight.w700,
    32,
    40,
  ).copyWith(fontFeatures: UsaydFonts.tabular),
  hand: _hand(19, 28),
  quranReaderL: _quran(28, 60),
  quranReaderM: _quran(24, 52),
  quranInline: _quran(20, 40),
);
