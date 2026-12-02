part of '../usayd_colors.dart';

/// Fixed palettes that do not follow light/dark: always-night surfaces
/// (splash, video stage) and the kids-only illustration accents
/// (`AGE_ADAPTIVE_UI.md` v0.9 — never text on parchment unless checked).
abstract final class UsaydPalette {
  // Always-night (splash `u-splash-*`, video `u-video`).
  static const nightBrand = Color(0xFF0F2529);
  static const nightText = Color(0xFFF4EDDF);
  static const nightText2 = Color(0xFFBFB8A9);
  static const nightText3 = Color(0xFF958F83);
  static const nightLamp = Color(0xFFE8B04B);
  static const videoStage = Color(0xFF0A1A1D);
  static const videoTile = Color(0xFF17363B);
  static const videoText = Color(0xFFB7B0A2);

  // Night glass (`.u-circ`, `.u-mglass`, secondary-on-night buttons).
  static const glassFill = Color(0x17FFFFFF);
  static const glassFillStrong = Color(0x1AFFFFFF);
  static const glassBorder = Color(0x29FFFFFF);
  static const glassBorderSoft = Color(0x24FFFFFF);
  static const glassHighlight = Color(0x38FFFFFF);
  static const starStroke = Color(0x16E8B04B);

  // Kids accents.
  static const kidsGold = Color(0xFFF6C453);
  static const kidsGoldSoft = Color(0xFFF7D589);
  static const kidsOrange = Color(0xFFF29E4C);
  static const kidsMint = Color(0xFF5CC2A8);
  static const kidsLeaf = Color(0xFF5DBB63);
  static const kidsSky = Color(0xFF7EC8E3);
  static const kidsCoral = Color(0xFFF28A7A);
  static const kidsCream = Color(0xFFFFF6E0);
  static const kidsNight = Color(0xFF173A44);
  static const kidsHills = Color(0xFF2E6A4E);
  static const kidsHillsLight = Color(0xFF3F8A63);
  static const kidsInk = Color(0xFF2B2118);
  static const kidsHeaderGlow = Color(0x47F2C463);
  static const onKidsAccent = Color(0xFF14120E);
  static const onOk = Color(0xFFFFFFFF);
}
