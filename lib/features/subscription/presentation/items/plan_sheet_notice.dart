part of '../plan_sheet.dart';

/// What replaces the prices and Subscribe: no price and no Subscribe or Pay
/// button is ever built here.
class _Notice extends StatelessWidget {
  const _Notice({
    required this.viewModel,
    required this.plan,
    required this.availability,
  });

  final PlanSheetViewModel viewModel;
  final SubscriptionPlan plan;
  final PlanAvailability availability;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (title, body, tone) = switch (availability) {
      PlanAvailability.soon => (
        l10n.planSoonTitle,
        l10n.planSoonBody,
        AlertTone.info,
      ),
      PlanAvailability.countryNotServed => (
        l10n.planCountryTitle,
        l10n.planCountryBody,
        AlertTone.info,
      ),
      PlanAvailability.guardian => (
        l10n.planGuardianTitle,
        l10n.planGuardianBody,
        AlertTone.lock,
      ),
      _ => (l10n.planSignInTitle, null, AlertTone.info),
    };
    if (availability == PlanAvailability.guardian &&
        sl<FeatureFlags>().guardianConsentV1) {
      return const AskGuardianCard();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        InlineAlert(title: title, body: body, tone: tone),
        switch (availability) {
          PlanAvailability.guardian => const SizedBox.shrink(),
          PlanAvailability.signedOut => UsaydButton(
            label: l10n.planSignIn,
            expand: true,
            onPressed: () => context.go(AppRoute.auth),
          ),
          _ => _WaitlistButton(
            viewModel: viewModel,
            planId: plan.id,
            label: availability == PlanAvailability.soon
                ? l10n.planNotifyMe
                : l10n.planJoinWaitlist,
          ),
        },
      ],
    );
  }
}

class _WaitlistButton extends StatelessWidget {
  const _WaitlistButton({
    required this.viewModel,
    required this.planId,
    required this.label,
  });

  final PlanSheetViewModel viewModel;
  final String planId;
  final String label;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
      bloc: viewModel.notified,
      builder: (context, state) {
        final done = state.data;
        return UsaydButton(
          label: done ? l10n.planNotified : label,
          icon: done ? UsaydIcons.circleCheck : UsaydIcons.bellRing,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: done
              ? null
              : () async {
                  final toast = context.toast;
                  final ok = await viewModel.notifyMe(planId);
                  if (ok) {
                    toast.success(l10n.planNotifiedToast);
                  } else {
                    toast.error(l10n.planNotifyFailed);
                  }
                },
        );
      },
    );
  }
}
