part of '../login_screen.dart';

/// “Welcome back” + subtitle + “Secure sign-in” chip.
class _LoginHeading extends StatelessWidget {
  const _LoginHeading();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: UsaydSpace.s8,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(l10n.loginWelcome, style: context.type.h2),
            ),
            Text(
              l10n.loginSubtitle,
              style: context.type.caption.copyWith(color: context.tokens.tx2),
            ),
          ],
        ),
        StatusChip(
          label: l10n.loginSecure,
          tone: ChipTone.ok,
          icon: UsaydIcons.shieldCheck,
        ),
      ],
    );
  }
}
