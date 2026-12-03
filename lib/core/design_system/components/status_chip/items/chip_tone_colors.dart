part of '../status_chip.dart';

class _ChipToneColors {
  const _ChipToneColors(this.background, this.foreground);

  final Color background;
  final Color foreground;

  static _ChipToneColors of(
    UsaydColors c,
    ChipTone tone, {
    required bool onNight,
  }) {
    if (onNight) {
      return _ChipToneColors(UsaydPalette.glassFillStrong, c.txOnBrand);
    }
    return switch (tone) {
      ChipTone.neutral => _ChipToneColors(c.bgSubtle, c.tx2),
      ChipTone.ok => _ChipToneColors(c.okBg, c.ok),
      ChipTone.warn => _ChipToneColors(c.warnBg, c.warn),
      ChipTone.err => _ChipToneColors(c.errBg, c.err),
      ChipTone.info => _ChipToneColors(c.infoBg, c.info),
      ChipTone.ai => _ChipToneColors(c.aiBg, c.ai),
      ChipTone.lock => _ChipToneColors(c.lockBg, c.lock),
      ChipTone.clay => _ChipToneColors(c.clayBg, c.clay),
      ChipTone.brand => _ChipToneColors(c.bgBrandSoft, c.txBrand),
      ChipTone.lamp => _ChipToneColors(c.lamp, c.onLamp),
    };
  }
}
