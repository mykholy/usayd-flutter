part of '../plan_sheet.dart';

/// Price of the chosen term, the term switcher, renewal and policy text, and
/// Subscribe. Shown only when checkout is on and the learner may subscribe.
class _Prices extends StatelessWidget {
  const _Prices({
    required this.viewModel,
    required this.plan,
    required this.hasOtherPlan,
  });

  final PlanSheetViewModel viewModel;
  final SubscriptionPlan plan;

  /// The learner has an active plan, and this one is not it.
  final bool hasOtherPlan;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    final c = context.tokens;
    return BlocBuilder<GenericCubit<PlanTerm>, GenericCubitState<PlanTerm>>(
      bloc: viewModel.term,
      builder: (context, state) {
        final price = plan.termPrice(state.data) ?? plan.terms.first;
        final saving = price.savingMinor;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s14,
          children: [
            const SampleDataTag(),
            SegmentedControl<PlanTerm>(
              options: [
                for (final t in plan.terms)
                  SegmentOption(value: t.term, label: t.term.label(context)),
              ],
              selected: price.term,
              onChanged: viewModel.pickTerm,
              expand: true,
            ),
            Text(
              planMoney(
                context,
                price.amountMinor,
                price.currency,
                exponent: price.exponent,
              ),
              key: const ValueKey('plan-price'),
              style: context.type.h1,
            ),
            Text(
              price.term.billed(context),
              style: context.type.caption.copyWith(color: c.tx2),
            ),
            Wrap(
              spacing: UsaydSpace.s8,
              runSpacing: UsaydSpace.s6,
              children: [
                Text(
                  l10n.planPerLesson(
                    planMoney(
                      context,
                      price.perLessonMinor,
                      price.currency,
                      exponent: price.exponent,
                    ),
                  ),
                  style: context.type.body,
                ),
                if (saving != null)
                  StatusChip(
                    label: l10n.planSaving(
                      planMoney(
                        context,
                        saving,
                        price.currency,
                        exponent: price.exponent,
                      ),
                    ),
                    tone: ChipTone.ok,
                  ),
                if (price.vatIncluded)
                  Text(
                    l10n.planVatIncluded,
                    style: context.type.caption.copyWith(color: c.tx2),
                  ),
              ],
            ),
            if (plan.renewalNote case final note?)
              _Note(title: l10n.planRenewalTitle, text: note.of(lang)),
            if (plan.policy case final policy?)
              _Note(title: l10n.planPolicyTitle, text: policy.of(lang)),
            if (plan.isCurrent)
              const SizedBox.shrink()
            else if (hasOtherPlan)
              UsaydButton(
                label: l10n.planContactSupport,
                variant: UsaydButtonVariant.secondary,
                expand: true,
                onPressed: () {
                  Navigator.of(context).pop();
                  context.push(AppRoute.web(WebDestination.support));
                },
              )
            else
              UsaydButton(
                label: l10n.planSubscribe,
                expand: true,
                onPressed: () {
                  viewModel.choose(plan);
                  Navigator.of(context).pop();
                  context.push(
                    viewModel.hasTeacher(plan.id)
                        ? AppRoute.subscribeSchedule
                        : AppRoute.teachers,
                  );
                },
              ),
          ],
        );
      },
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: UsaydSpace.s2,
      children: [
        Text(title, style: context.type.label),
        Text(text, style: context.type.caption.copyWith(color: c.tx2)),
      ],
    );
  }
}
