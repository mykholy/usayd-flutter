part of '../otp_code_field.dart';

/// One code box. [rise] 0…1 drives the entrance; [success] 0…1 the green
/// sweep. The digit pops in with a short elastic scale.
class _OtpCell extends StatelessWidget {
  const _OtpCell({
    required this.digit,
    required this.active,
    required this.error,
    required this.success,
    required this.rise,
    required this.caret,
    required this.motion,
  });

  final String? digit;
  final bool active;
  final bool error;
  final double success;
  final double rise;
  final Animation<double> caret;
  final bool motion;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final filled = digit != null;
    final base = error
        ? c.err
        : active
        ? c.focus
        : filled
        ? c.tx2
        : c.lineStrong;
    final border = Color.lerp(base, c.ok, success)!;
    final fill = Color.lerp(
      error
          ? Color.alphaBlend(c.errBg.withValues(alpha: 0.5), c.bgRaised)
          : c.bgRaised,
      c.okBg,
      success,
    )!;
    final cell = AnimatedContainer(
      duration: motion ? const Duration(milliseconds: 180) : Duration.zero,
      height: 60,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(UsaydRadius.md),
        border: Border.all(
          color: border,
          width: active || error || success > 0 ? 2 : 1.5,
        ),
        boxShadow: [
          if (active)
            BoxShadow(color: c.focus.withValues(alpha: 0.2), spreadRadius: 4),
          ...c.sh1,
        ],
      ),
      child: filled
          ? TweenAnimationBuilder<double>(
              key: ValueKey(digit),
              tween: Tween(begin: motion ? 0.4 : 1, end: 1),
              duration: motion
                  ? const Duration(milliseconds: 320)
                  : Duration.zero,
              curve: Curves.elasticOut,
              builder: (context, s, child) =>
                  Transform.scale(scale: s, child: child),
              child: Text(
                digit!,
                // Codes stay on the sans `numeric` style (tabular figures);
                // the Naskh display face is for headings, not digits.
                style: context.type.numeric.copyWith(
                  color: Color.lerp(c.tx, c.ok, success),
                  fontSize: 26,
                  height: 32 / 26,
                ),
              ),
            )
          : active
          ? _OtpCaret(animation: caret)
          : null,
    );
    return Opacity(
      opacity: rise,
      child: Transform.translate(
        offset: Offset(0, 14 * (1 - rise)),
        child: cell,
      ),
    );
  }
}
