/// Spacing scale (`tokens.json` → space).
abstract final class UsaydSpace {
  static const double s0 = 0;
  static const double s2 = 2;
  static const double s4 = 4;
  static const double s6 = 6;
  static const double s8 = 8;
  static const double s10 = 10;
  static const double s12 = 12;
  static const double s14 = 14;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;
  static const double s64 = 64;
  static const double s80 = 80;
  static const double s96 = 96;

  /// Screen gutter on phones (`.u-sheet` padding-inline).
  static const double gutter = 16;
}

/// Corner radii (`tokens.json` → radius).
abstract final class UsaydRadius {
  static const double xs = 4;
  static const double sm = 6;
  static const double ico = 12;
  static const double md = 14;
  static const double lg = 20;
  static const double xl = 28;
  static const double full = 999;
}

/// Component sizes (§5.3 of the UI build prompt).
abstract final class UsaydSize {
  static const double touchMin = 44;
  static const double input = 52;
  static const double buttonSm = 36;
  static const double buttonMd = 44;
  static const double buttonLg = 52;
  static const double slideTrack = 60;
  static const double slideThumb = 52;
  static const double headerControl = 44;

  /// Android / Material minimum touch target. Controls drawn smaller (the
  /// 44 px header circles) pad their hit area up to it.
  static const double platformTouchMin = 48;
  static const double iconS = 16;
  static const double iconM = 20;
  static const double iconL = 24;
  static const double iconBox = 40;
  static const double focusRing = 2;
  static const double listRowMin = 56;
  static const double tabBarMin = 48;
  static const double avatar = 40;
  static const double sheetOverlap = 26;
  static const double headerBottomPad = 38;
  static const double patternTile = 56;
  static const double grabHandleWidth = 40;
  static const double grabHandleHeight = 4;
  static const double hairline = 1;
  static const double progressHeight = 8;
}
