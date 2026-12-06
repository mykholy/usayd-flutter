part of '../slide_to_confirm.dart';

class _SlideColors {
  const _SlideColors({
    required this.track,
    required this.fill,
    required this.label,
    required this.thumb,
    required this.thumbIcon,
    this.border,
  });

  final Color track, fill, label, thumb, thumbIcon;

  /// Hairline around the track; only the glass (disabled-on-night) look
  /// needs one to read against the photo.
  final Color? border;

  static _SlideColors of(
    BuildContext context,
    SlideToConfirmTone tone, {
    required bool disabled,
  }) {
    final c = context.tokens;
    if (disabled) {
      // The lamp tone lives on night heroes: a parchment “sunken” pill there
      // glares brighter than the enabled state. Fall back to night glass so
      // the control recedes instead.
      if (tone == SlideToConfirmTone.lamp && context.onNight) {
        return _SlideColors(
          track: UsaydPalette.glassFill,
          fill: Colors.transparent,
          label: c.txOnBrand2,
          thumb: UsaydPalette.glassHighlight,
          thumbIcon: c.txOnBrand2,
          border: UsaydPalette.glassBorder,
        );
      }
      return _SlideColors(
        track: c.bgSunken,
        fill: c.bgSubtle,
        label: c.tx2,
        thumb: c.bgRaised,
        thumbIcon: c.tx3,
      );
    }
    return switch (tone) {
      SlideToConfirmTone.lamp => _SlideColors(
        track: c.lamp,
        fill: c.bgRaised.withValues(alpha: 0.35),
        label: c.onLamp,
        thumb: c.bgBrand,
        thumbIcon: c.lamp,
      ),
      SlideToConfirmTone.night => _SlideColors(
        track: c.bgBrand,
        fill: c.lamp.withValues(alpha: 0.18),
        label: c.txOnBrand,
        thumb: c.lamp,
        thumbIcon: c.onLamp,
      ),
      SlideToConfirmTone.primary => _SlideColors(
        track: c.act,
        fill: c.onAct.withValues(alpha: 0.12),
        label: c.onAct,
        thumb: c.onAct,
        thumbIcon: c.act,
      ),
    };
  }
}
