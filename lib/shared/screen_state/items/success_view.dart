part of '../screen_state_view.dart';

/// Inline status (role=status) above the content.
class _SuccessView extends StatelessWidget {
  const _SuccessView({required this.message, required this.child});

  final String message;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: UsaydSpace.s16,
    children: [
      InlineAlert(title: message, tone: AlertTone.ok),
      child,
    ],
  );
}
