part of '../usayd_typography.dart';

TextStyle _arDisplay(FontWeight w, double size, double line) =>
    _style(UsaydFonts.display, UsaydFonts.displayFallback, w, size, line);

TextStyle _arText(FontWeight w, double size, double line) =>
    _style(UsaydFonts.textArabic, UsaydFonts.textArabicFallback, w, size, line);

// Alexandria is a wide, heavy geometric face: display sizes are smaller than
// the old Naskh scale and need less leading (~1.35). Body copy keeps the
// Arabic minimum line-height of 1.6.
final _arabicScale = UsaydTypography(
  displayXL: _arDisplay(FontWeight.w800, 48, 66),
  displayL: _arDisplay(FontWeight.w800, 40, 56),
  h1: _arDisplay(FontWeight.w800, 32, 46),
  h2: _arDisplay(FontWeight.w700, 26, 38),
  h3: _arDisplay(FontWeight.w700, 20, 30),
  title: _arDisplay(FontWeight.w600, 17, 27),
  bodyL: _arText(FontWeight.w400, 19, 32),
  body: _arText(FontWeight.w400, 17, 29),
  bodyS: _arText(FontWeight.w400, 14, 23),
  caption: _arText(FontWeight.w400, 12, 20),
  label: _arDisplay(FontWeight.w600, 15, 24),
  labelS: _arText(FontWeight.w600, 13, 21),
  numeric: _arDisplay(
    FontWeight.w700,
    32,
    42,
  ).copyWith(fontFeatures: UsaydFonts.tabular),
  hand: _hand(20, 32),
  quranReaderL: _quran(28, 60),
  quranReaderM: _quran(24, 52),
  quranInline: _quran(20, 40),
);
