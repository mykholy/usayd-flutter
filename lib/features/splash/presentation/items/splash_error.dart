part of '../splash_screen.dart';

/// Bootstrap failure: “We couldn’t load this · BOOTSTRAP_FAILED” + Retry.
class _SplashError extends StatelessWidget {
  const _SplashError({required this.code, required this.onRetry});

  final String code;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(UsaydSpace.s24),
      child: UsaydCard(
        child: StatePanel(
          kind: StatePanelKind.error,
          title: context.l10n.stateErrorTitle,
          body: context.l10n.stateErrorBody(code),
          actionLabel: context.l10n.stateRetry,
          onAction: onRetry,
        ),
      ),
    ),
  );
}
