part of '../usayd_button.dart';

/// Resolved colours and metrics for one button state.
class _ButtonStyleResolver {
  const _ButtonStyleResolver({
    required this.background,
    required this.foreground,
    required this.border,
    required this.height,
    required this.text,
    required this.glossy,
  });

  final Color background;
  final Color foreground;
  final BorderSide border;
  final double height;
  final TextStyle text;
  final bool glossy;

  static _ButtonStyleResolver resolve(
    BuildContext context, {
    required UsaydButtonVariant variant,
    required UsaydButtonSize size,
    required bool enabled,
  }) {
    final c = context.tokens;
    final t = context.type;
    final mode = context.mode;
    final height = switch (size) {
      UsaydButtonSize.sm => UsaydSize.buttonSm,
      UsaydButtonSize.md => UsaydSize.buttonMd,
      UsaydButtonSize.lg => mode.buttonHeight,
    };
    final minHeight = size == UsaydButtonSize.sm ? height : mode.minTarget;
    final text = _text(t, size, mode.isKids);
    if (!enabled) {
      return _ButtonStyleResolver(
        background: c.bgSunken,
        foreground: c.tx3,
        border: BorderSide.none,
        height: height < minHeight ? minHeight : height,
        text: text,
        glossy: false,
      );
    }
    final (bg, fg, side, glossy) = switch (variant) {
      UsaydButtonVariant.primary => (c.act, c.onAct, BorderSide.none, false),
      UsaydButtonVariant.accent => (c.lamp, c.onLamp, BorderSide.none, false),
      UsaydButtonVariant.secondary => (
        c.bgRaised,
        c.tx,
        BorderSide(color: c.isDark ? c.lineStrong : c.bgSunken, width: 1.5),
        false,
      ),
      UsaydButtonVariant.secondaryOnNight => (
        UsaydPalette.glassFillStrong,
        c.txOnBrand,
        const BorderSide(color: UsaydPalette.glassBorder),
        false,
      ),
      UsaydButtonVariant.ghost => (
        Colors.transparent,
        c.txBrand,
        BorderSide.none,
        false,
      ),
      UsaydButtonVariant.danger => (c.err, c.onErr, BorderSide.none, false),
    };
    return _ButtonStyleResolver(
      background: bg,
      foreground: fg,
      border: side,
      height: height < minHeight ? minHeight : height,
      text: text,
      glossy: glossy,
    );
  }

  static TextStyle _text(UsaydTypography t, UsaydButtonSize size, bool kids) {
    final base = switch (size) {
      UsaydButtonSize.sm => t.labelS,
      UsaydButtonSize.md => t.label,
      UsaydButtonSize.lg => t.label.copyWith(fontSize: t.label.fontSize! + 1),
    };
    return kids ? base.copyWith(fontWeight: FontWeight.w700) : base;
  }
}
