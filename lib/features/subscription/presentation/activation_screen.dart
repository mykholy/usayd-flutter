import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/common/clock.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/activation_entities.dart';
import 'plan_money.dart';
import 'view_models/activation_view_model.dart';
import 'view_models/plan_sheet_view_model.dart';

part 'items/activation_lessons.dart';

/// UX-MOBILE-018-WELCOME · “You're subscribed”. Shown once the server
/// confirms the payment. Plan, dates, credits and the lessons are the
/// server's; this screen decides nothing. While the server is still setting
/// up the lessons it says so and can ask again: never a blank screen. It
/// says “subscribed” only once the server has settled: not while loading,
/// after a failure or while it is still processing.
class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});

  @override
  State<ActivationScreen> createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final viewModel = sl<ActivationViewModel>();
  final blocked = !sl<FeatureFlags>().checkoutV1;

  @override
  void initState() {
    super.initState();
    if (!blocked) unawaited(viewModel.load());
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  /// Books the rest (partial) or the first lesson (credits first): the draft
  /// gets the server's plan and teacher, and the schedule opens on a free
  /// week. Without an offer the Schedule tab is where lessons are booked.
  void _book() {
    final ready = viewModel.prepareBooking(sl<SubscribeDraft>());
    unawaited(
      context.push(ready ? AppRoute.subscribeSchedule : AppRoute.schedule),
    );
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<GenericCubit<Activation?>, GenericCubitState<Activation?>>(
        bloc: viewModel.activation,
        builder: (context, state) => _scaffold(
          context,
          state.data != null &&
              state.data!.outcome != ActivationOutcome.processing,
        ),
      );

  Widget _scaffold(BuildContext context, bool confirmed) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-018-WELCOME',
      onRefresh: blocked ? null : viewModel.load,
      header: NightHeader(
        title: confirmed ? l10n.activationTitle : l10n.billingTitle,
        onBack: () => context.go(AppRoute.home),
      ),
      body: blocked
          ? InlineAlert(
              title: l10n.planSoonTitle,
              body: l10n.planSoonBody,
              tone: AlertTone.lock,
            )
          : CubitStateView<Activation>(
              cubit: viewModel.activation,
              onRetry: () => unawaited(viewModel.load()),
              data: (a) => a.outcome == ActivationOutcome.processing
                  ? _Processing(onRetry: () => unawaited(viewModel.load()))
                  : _Welcome(
                      activation: a,
                      viewModel: viewModel,
                      onBook: _book,
                    ),
            ),
      stickyCta: UsaydButton(
        key: const ValueKey('activation-done'),
        label: l10n.activationDone,
        size: UsaydButtonSize.lg,
        expand: true,
        onPressed: () => context.go(AppRoute.home),
      ),
    );
  }
}

class _Processing extends StatelessWidget {
  const _Processing({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      key: const ValueKey('activation-processing'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        InlineAlert(
          tone: AlertTone.info,
          title: l10n.activationProcessingTitle,
          body: l10n.activationProcessingBody,
        ),
        UsaydButton(
          key: const ValueKey('activation-retry'),
          label: l10n.stateRetry,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: onRetry,
        ),
      ],
    );
  }
}

class _Welcome extends StatelessWidget {
  const _Welcome({
    required this.activation,
    required this.viewModel,
    required this.onBook,
  });

  final Activation activation;
  final ActivationViewModel viewModel;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = activation;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        const _Celebrate(),
        _Summary(activation: a, first: viewModel.first),
        if (a.outcome == ActivationOutcome.partial)
          _Book(
            key: const ValueKey('activation-partial'),
            tone: AlertTone.warn,
            title: l10n.activationPartial(a.toBook),
            action: l10n.activationBookThem,
            onBook: onBook,
          ),
        if (a.outcome == ActivationOutcome.creditsFirst)
          _Book(
            key: const ValueKey('activation-credits-first'),
            tone: AlertTone.info,
            title: l10n.activationCreditsFirst,
            action: l10n.activationBookFirst,
            onBook: onBook,
          ),
        if (a.lessons.isNotEmpty) _Lessons(activation: a, viewModel: viewModel),
        if (a.paymentId != null)
          UsaydButton(
            key: const ValueKey('activation-receipt'),
            label: l10n.activationReceipt,
            variant: UsaydButtonVariant.ghost,
            expand: true,
            onPressed: () => unawaited(context.push(AppRoute.billing)),
          ),
      ],
    );
  }
}

/// A check that settles in, still when the learner turned animations off.
class _Celebrate extends StatelessWidget {
  const _Celebrate();

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final c = context.tokens;
    return Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: still ? 1 : 0.6, end: 1),
        duration: still ? Duration.zero : const Duration(milliseconds: 450),
        curve: Curves.easeOutBack,
        builder: (context, scale, child) =>
            Transform.scale(scale: scale, child: child),
        child: ExcludeSemantics(
          child: Icon(
            UsaydIcons.circleCheck,
            key: const ValueKey('activation-celebrate'),
            size: 64,
            color: c.ok,
          ),
        ),
      ),
    );
  }
}

class _Book extends StatelessWidget {
  const _Book({
    super.key,
    required this.tone,
    required this.title,
    required this.action,
    required this.onBook,
  });

  final AlertTone tone;
  final String title;
  final String action;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: UsaydSpace.s8,
    children: [
      InlineAlert(tone: tone, title: title),
      UsaydButton(
        key: const ValueKey('activation-book'),
        label: action,
        expand: true,
        onPressed: onBook,
      ),
    ],
  );
}
