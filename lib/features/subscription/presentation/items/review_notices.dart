part of '../checkout_review_screen.dart';

/// Everything that is not “times kept and a price”: partial hold, taken,
/// expired, not sold, too many attempts, failure.
class _Notice extends StatelessWidget {
  const _Notice({required this.viewModel, required this.phase});

  final CheckoutReviewViewModel viewModel;
  final CheckoutPhase phase;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final zone = sl<SubscribeDraft>().learnerZoneId ?? 'Asia/Riyadh';
    final taken = viewModel.hold.state.data?.taken ?? const <DateTime>[];
    final (title, body, label, onTap) = switch (phase) {
      CheckoutPhase.partial => (
        l10n.reviewPartialTitle,
        [
          for (final t in taken)
            '${fmt.shortDate(t, zone)} · ${fmt.time(t, zone)}',
        ].join('\n'),
        l10n.reviewPickAgain,
        () => context.pop(),
      ),
      CheckoutPhase.taken => (
        l10n.reviewTakenTitle,
        l10n.reviewPartialBody,
        l10n.reviewPickAgain,
        () => context.pop(),
      ),
      CheckoutPhase.expired => (
        l10n.reviewExpiredTitle,
        l10n.reviewExpiredBody,
        l10n.reviewHoldAgain,
        () => unawaited(viewModel.holdAgain()),
      ),
      CheckoutPhase.notSold => (
        l10n.reviewNotSoldTitle,
        l10n.planCountryBody,
        l10n.planJoinWaitlist,
        () => context.go(AppRoute.plans),
      ),
      CheckoutPhase.tooMany => (
        l10n.reviewTooManyTitle,
        l10n.reviewTooManyBody,
        l10n.reviewTryAgain,
        () => unawaited(viewModel.start()),
      ),
      CheckoutPhase.needsConsent => (
        l10n.switcherNeedsApproval(
          sl<SubscribeDraft>().forChild.state.data?.name ?? '',
        ),
        '',
        l10n.familyTitle,
        () => unawaited(context.push(AppRoute.guardianChildren)),
      ),
      _ => (
        l10n.stateErrorTitle,
        l10n.stateErrorBody(viewModel.lastFailure?.errorMessage ?? ''),
        l10n.reviewTryAgain,
        () => unawaited(viewModel.start()),
      ),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        InlineAlert(
          key: ValueKey('review-${phase.name}'),
          title: title,
          body: body.isEmpty ? null : body,
          tone: AlertTone.warn,
        ),
        UsaydButton(label: label, expand: true, onPressed: onTap),
      ],
    );
  }
}
