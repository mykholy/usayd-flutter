import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../auth/presentation/child_account.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import '../../guardian/presentation/ask_guardian_card.dart';
import '../domain/entities/learner_ref.dart';
import '../domain/entities/subscription_entities.dart';
import 'plan_money.dart';
import 'view_models/plan_sheet_view_model.dart';

part 'items/plan_sheet_notice.dart';
part 'items/plan_sheet_prices.dart';

/// Opens the plan sheet for [planId] (USYD-773). Every entry point uses it:
/// the plans screen, a link to a plan, the end of the assessment…
Future<void> showPlanSheet(BuildContext context, String planId) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PlanSheet(planId: planId),
    );

/// The plan sheet: lessons, length and term, the price from the server and
/// what replaces it when checkout is off, the country is not served, the
/// learner is a child or is signed out.
class PlanSheet extends StatefulWidget {
  const PlanSheet({super.key, required this.planId});

  final String planId;

  @override
  State<PlanSheet> createState() => _PlanSheetState();
}

class _PlanSheetState extends State<PlanSheet> {
  final viewModel = sl<PlanSheetViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final signedIn =
        context.watch<SessionCubit>().state.data.status ==
        SessionStatus.signedIn;
    return ContentSheet(
      child: Flexible(
        child: SingleChildScrollView(
          // The choice can fall back to “myself” while the sheet is open.
          child:
              BlocBuilder<
                GenericCubit<LearnerRef?>,
                GenericCubitState<LearnerRef?>
              >(
                bloc: viewModel.chosenChild,
                builder: (context, _) => CubitStateView<PlanCatalog>(
                  cubit: viewModel.catalog,
                  onRetry: viewModel.load,
                  isEmpty: (c) => c.byId(widget.planId) == null,
                  data: (catalog) => _Body(
                    viewModel: viewModel,
                    plan: catalog.byId(widget.planId)!,
                    catalog: catalog,
                    availability: viewModel.availability(
                      catalog,
                      isChild: context.isChildAccount,
                      signedIn: signedIn,
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.viewModel,
    required this.plan,
    required this.catalog,
    required this.availability,
  });

  final PlanSheetViewModel viewModel;
  final SubscriptionPlan plan;
  final PlanCatalog catalog;
  final PlanAvailability availability;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final lang = Localizations.localeOf(context).languageCode;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        if (viewModel.forChild case final child?)
          Text(
            l10n.switcherFor(child.name),
            key: const ValueKey('plan-for-child'),
            style: context.type.label,
          ),
        Row(
          spacing: UsaydSpace.s8,
          children: [
            Expanded(child: Text(plan.name.of(lang), style: context.type.h2)),
            if (plan.isCurrent && viewModel.forChild == null)
              StatusChip(label: l10n.planYourPlan, tone: ChipTone.ok),
          ],
        ),
        Text(
          l10n.planLessonsLine(
            context.fmt.count(plan.lessonsPerMonth),
            context.fmt.count(plan.minutesPerLesson),
          ),
          style: context.type.body.copyWith(color: context.tokens.tx2),
        ),
        switch (availability) {
          PlanAvailability.ready => _Prices(
            viewModel: viewModel,
            plan: plan,
            hasOtherPlan:
                viewModel.forChild == null &&
                catalog.plans.any((p) => p.isCurrent),
          ),
          _ => _Notice(
            viewModel: viewModel,
            plan: plan,
            availability: availability,
          ),
        },
      ],
    );
  }
}
