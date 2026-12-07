import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/connection/connection_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../domain/entities/checkout_entities.dart';
import 'plan_money.dart';
import 'view_models/checkout_review_view_model.dart';
import 'view_models/plan_sheet_view_model.dart';

part 'items/review_notices.dart';
part 'items/review_quote.dart';
part 'items/review_summary.dart';

/// UX-MOBILE-018-REVIEW · the chosen times are kept for a short while, the
/// server's price is shown, and Pay opens once the learner agrees. The hold
/// length, the totals and the tax are the server's; the app only shows them.
class CheckoutReviewScreen extends StatefulWidget {
  const CheckoutReviewScreen({super.key});

  @override
  State<CheckoutReviewScreen> createState() => _CheckoutReviewScreenState();
}

class _CheckoutReviewScreenState extends State<CheckoutReviewScreen> {
  final viewModel = sl<CheckoutReviewViewModel>();
  final draft = sl<SubscribeDraft>();
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.start());
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      viewModel.tick();
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    unawaited(viewModel.leave());
    viewModel.dispose();
    super.dispose();
  }

  void _announce(String message) => unawaited(
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final blocked = !sl<FeatureFlags>().checkoutV1 || context.mode.isKids;
    return BlocListener<GenericCubit<bool>, GenericCubitState<bool>>(
      bloc: viewModel.oneMinuteLeft,
      listener: (context, state) {
        if (state.data) _announce(l10n.reviewHoldWarn);
      },
      child: UsaydMobileScaffold(
        screenId: 'UX-MOBILE-018-REVIEW',
        header: NightHeader(
          title: l10n.reviewTitle,
          onBack: () =>
              context.canPop() ? context.pop() : context.go(AppRoute.plans),
          actions: [
            HeaderActions(
              icon: UsaydIcons.lifeBuoy,
              label: l10n.commonHelpSupport,
              route: AppRoute.web(WebDestination.support),
            ),
          ],
        ),
        body: blocked
            ? InlineAlert(
                title: context.mode.isKids
                    ? l10n.planGuardianTitle
                    : l10n.planSoonTitle,
                body: context.mode.isKids
                    ? l10n.planGuardianBody
                    : l10n.planSoonBody,
                tone: AlertTone.lock,
              )
            : BlocBuilder<
                GenericCubit<CheckoutPhase>,
                GenericCubitState<CheckoutPhase>
              >(
                bloc: viewModel.phase,
                builder: (context, state) => switch (state.data) {
                  CheckoutPhase.holding => const SkeletonView(count: 2),
                  CheckoutPhase.held => _Held(
                    viewModel: viewModel,
                    draft: draft,
                  ),
                  final p => _Notice(viewModel: viewModel, phase: p),
                },
              ),
        stickyCta: blocked
            ? null
            : BlocBuilder<
                GenericCubit<CheckoutPhase>,
                GenericCubitState<CheckoutPhase>
              >(
                bloc: viewModel.phase,
                builder: (context, phase) => phase.data == CheckoutPhase.held
                    ? _PayButton(viewModel: viewModel)
                    : const SizedBox.shrink(),
              ),
      ),
    );
  }
}
