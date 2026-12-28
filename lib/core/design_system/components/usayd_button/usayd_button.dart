import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_focus_ring.dart';
import '../../foundation/usayd_icon.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';
import '../../tokens/usayd_typography.dart';

part 'items/button_style_resolver.dart';
part 'items/button_content.dart';
part 'items/button_loading.dart';
part 'items/disabled_reason.dart';

/// Visual variants (`.u-btn.p/.a/.s/.g/.d`; glass on night per v0.7).
enum UsaydButtonVariant {
  primary,
  accent,
  secondary,
  secondaryOnNight,
  ghost,
  danger,
}

/// Size steps; the mode raises the minimum target (Kids 56).
enum UsaydButtonSize { sm, md, lg }

/// Primary action button.
///
/// A disabled button always explains why: pass [disabledReason]; it renders
/// under the button and is read by screen readers. [loading] shows a spinner,
/// announces politely and ignores taps.
class UsaydButton extends StatefulWidget {
  const UsaydButton({
    super.key,
    this.semanticLabel,
    required this.label,
    required this.onPressed,
    this.variant = UsaydButtonVariant.primary,
    this.size = UsaydButtonSize.md,
    this.icon,
    this.trailingIcon,
    this.loading = false,
    this.disabledReason,
    this.expand = false,
  });

  final String label;

  /// What a screen reader says when [label] alone is not enough to tell two
  /// buttons apart.
  final String? semanticLabel;
  final VoidCallback? onPressed;
  final UsaydButtonVariant variant;
  final UsaydButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool loading;
  final String? disabledReason;

  /// Full width (`.wide`).
  final bool expand;

  @override
  State<UsaydButton> createState() => _UsaydButtonState();
}

class _UsaydButtonState extends State<UsaydButton> {
  bool _pressed = false;

  bool get _enabled =>
      widget.onPressed != null &&
      widget.disabledReason == null &&
      !widget.loading;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final style = _ButtonStyleResolver.resolve(
      context,
      variant: widget.variant,
      size: widget.size,
      enabled: _enabled || widget.loading,
    );
    final motion = context.motion;
    final onTap = _enabled ? widget.onPressed : null;
    final button = AnimatedScale(
      scale: _pressed ? motion.pressScale : 1,
      duration: motion.press,
      child: UsaydFocusRing(
        child: Material(
          color: style.background,
          // Paper buttons are pills.
          shape: StadiumBorder(side: style.border),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            onHighlightChanged: _setPressed,
            child: _ButtonContent(button: widget, style: style),
          ),
        ),
      ),
    );
    // The whole minimum target (Pro 44, Kids 56) is one screen-reader node
    // and one hit area, so a 36 px `sm` button still meets the target size.
    final target = Semantics(
      button: true,
      enabled: _enabled,
      liveRegion: widget.loading,
      label: widget.semanticLabel ?? widget.label,
      hint: widget.disabledReason,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: context.mode.minTarget),
          child: Center(widthFactor: widget.expand ? null : 1, child: button),
        ),
      ),
    );
    final reason = widget.disabledReason;
    if (reason == null) return target;
    return Column(
      crossAxisAlignment: widget.expand
          ? CrossAxisAlignment.stretch
          : CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      spacing: UsaydSpace.s4,
      children: [
        target,
        _DisabledReason(text: reason),
      ],
    );
  }
}
