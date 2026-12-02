part of '../usayd_button.dart';

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({required this.button, required this.style});

  final UsaydButton button;
  final _ButtonStyleResolver style;

  @override
  Widget build(BuildContext context) {
    final fg = style.foreground;
    final horizontal = button.size == UsaydButtonSize.sm
        ? UsaydSpace.s14
        : UsaydSpace.s20;
    final leading = button.icon;
    final trailing = button.trailingIcon;
    final row = Row(
      mainAxisSize: button.expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: UsaydSpace.s8,
      children: [
        if (button.loading)
          _ButtonLoading(color: fg)
        else if (leading != null)
          UsaydIcon(leading, color: fg, size: UsaydSize.iconM),
        Flexible(
          child: Text(
            button.label,
            textAlign: TextAlign.center,
            style: style.text.copyWith(color: fg),
          ),
        ),
        if (trailing != null && !button.loading)
          UsaydIcon(trailing, color: fg, directional: true),
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: style.glossy
            ? LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.center,
                colors: [fg.withValues(alpha: 0.10), fg.withValues(alpha: 0)],
              )
            : null,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: style.height),
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: horizontal,
            vertical: UsaydSpace.s6,
          ),
          child: Center(widthFactor: button.expand ? null : 1, child: row),
        ),
      ),
    );
  }
}
