part of '../register_screen.dart';

/// “Verification code sent” on success; error copy with the stable code
/// (e.g. CONTACT_ALREADY_REGISTERED) on failure. Input is kept.
class _RegisterResult extends StatelessWidget {
  const _RegisterResult({required this.state});

  final GenericCubitState<bool?> state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final s = state;
    if (s is GenericUpdatedState<bool?> && s.data == true) {
      return InlineAlert(tone: AlertTone.ok, title: l10n.registerCodeSent);
    }
    if (s is GenericErrorState<bool?>) {
      final f = s.responseError;
      if (f?.kind == FailureKind.rateLimited) {
        return InlineAlert(
          tone: AlertTone.warn,
          title: l10n.stateRateLimited('${f?.retryAfter?.inSeconds ?? 60}'),
        );
      }
      return InlineAlert(
        tone: AlertTone.err,
        title: l10n.stateErrorTitle,
        body: l10n.stateErrorBody(f?.errorMessage ?? 'SERVER_ERROR'),
      );
    }
    return const SizedBox.shrink();
  }
}
