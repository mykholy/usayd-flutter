part of '../usayd_button.dart';

/// Reason shown under a disabled button. Excluded from semantics because the
/// button already exposes it as its hint.
class _DisabledReason extends StatelessWidget {
  const _DisabledReason({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Text(
      text,
      style: context.type.caption.copyWith(color: context.tokens.tx2),
    ),
  );
}
