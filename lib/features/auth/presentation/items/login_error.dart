part of '../login_screen.dart';

/// Sign-in failure. 429 → cooldown copy with the server retry time; any
/// other failure uses the generic error copy (never “account not found”).
class _LoginError extends StatelessWidget {
  const _LoginError({required this.failure});

  final Failure? failure;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final f = failure;
    if (f?.kind == FailureKind.rateLimited) {
      final seconds = f?.retryAfter?.inSeconds ?? 60;
      return InlineAlert(
        tone: AlertTone.warn,
        title: l10n.stateRateLimited('$seconds'),
      );
    }
    return InlineAlert(
      tone: AlertTone.err,
      title: l10n.stateErrorTitle,
      body: l10n.stateErrorBody(f?.errorMessage ?? 'INVALID_CREDENTIALS'),
    );
  }
}
