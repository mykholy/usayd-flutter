part of '../otp_code_field.dart';

/// Blinking caret in the active empty cell.
class _OtpCaret extends StatelessWidget {
  const _OtpCaret({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) => FadeTransition(
    opacity: animation,
    child: Container(
      width: 2,
      height: 26,
      decoration: BoxDecoration(
        color: context.tokens.focus,
        borderRadius: BorderRadius.circular(1),
      ),
    ),
  );
}
