import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/config/feature_flags.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/connection/reconnect_listener.dart';
import 'view_models/payment_view_model.dart';

/// UX-MOBILE-018-CONFIRM · what happens after Pay, until the server says.
/// Pops `true` when the payment ended without money taken, so the review
/// takes its held times back.
class PaymentConfirmScreen extends StatefulWidget {
  const PaymentConfirmScreen({super.key, this.quoteId, this.paymentId});

  /// The quote to pay; null to carry on with an open payment.
  final String? quoteId;

  /// From a return link: only used to ask the server.
  final String? paymentId;

  @override
  State<PaymentConfirmScreen> createState() => _PaymentConfirmScreenState();
}

class _PaymentConfirmScreenState extends State<PaymentConfirmScreen> {
  final viewModel = sl<PaymentViewModel>();
  final blocked = !sl<FeatureFlags>().checkoutV1;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _recheck);
    if (!blocked) unawaited(_start());
  }

  Future<void> _start() async {
    final quote = widget.quoteId;
    final payment = widget.paymentId;
    if (quote != null) {
      await viewModel.pay(quote);
    } else if (payment != null) {
      await viewModel.confirm(payment);
    } else {
      await viewModel.resume();
    }
    // Nothing open: there is nothing to wait for.
    if (mounted && viewModel.phase.state.data == PaymentPhase.idle) {
      context.go(AppRoute.home);
    }
  }

  void _recheck() {
    if (viewModel.phase.state.data == PaymentPhase.stillPending) {
      unawaited(viewModel.recheck());
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    viewModel.dispose();
    super.dispose();
  }

  void _backToReview() =>
      context.canPop() ? context.pop(true) : context.go(AppRoute.plans);

  /// Nothing was paid and nothing is open: the review gets its times back.
  bool get _unpaid => switch (viewModel.phase.state.data) {
    PaymentPhase.failed || PaymentPhase.notStarted => true,
    _ => false,
  };

  void _leave() => _unpaid ? _backToReview() : context.go(AppRoute.home);

  void _onPhase(PaymentPhase phase) {
    if (phase == PaymentPhase.succeeded) context.go(AppRoute.subscribeWelcome);
    if (phase == PaymentPhase.cancelled) _backToReview();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ReconnectListener(
      onReconnect: _recheck,
      child:
          BlocConsumer<
            GenericCubit<PaymentPhase>,
            GenericCubitState<PaymentPhase>
          >(
            bloc: viewModel.phase,
            listener: (_, state) => _onPhase(state.data),
            builder: (context, state) => PopScope(
              canPop: !_unpaid,
              onPopInvokedWithResult: (didPop, _) {
                if (!didPop) _backToReview();
              },
              child: UsaydMobileScaffold(
                screenId: 'UX-MOBILE-018-CONFIRM',
                header: NightHeader(title: l10n.paymentTitle, onBack: _leave),
                body: blocked
                    ? InlineAlert(
                        title: l10n.planSoonTitle,
                        body: l10n.planSoonBody,
                        tone: AlertTone.lock,
                      )
                    : _body(context, state.data),
              ),
            ),
          ),
    );
  }

  Widget _body(BuildContext context, PaymentPhase phase) {
    final l10n = context.l10n;
    final reason = viewModel.lastState?.reason;
    return switch (phase) {
      PaymentPhase.stillPending => _Answer(
        key: const ValueKey('payment-pending'),
        tone: AlertTone.info,
        title: l10n.paymentPending,
        body: l10n.paymentPendingBody,
        primary: l10n.paymentCheckAgain,
        onPrimary: _recheck,
        extra: viewModel.canContinue ? l10n.paymentContinue : null,
        onExtra: () => unawaited(viewModel.continuePayment()),
        secondary: l10n.activationDone,
        onSecondary: () => context.go(AppRoute.home),
      ),
      PaymentPhase.failed => _Answer(
        key: const ValueKey('payment-failed'),
        tone: AlertTone.warn,
        title: l10n.paymentDeclined,
        body: reason?.of(Localizations.localeOf(context).languageCode),
        primary: l10n.stateRetry,
        onPrimary: _backToReview,
      ),
      PaymentPhase.notStarted => _Answer(
        key: const ValueKey('payment-not-started'),
        tone: AlertTone.warn,
        title: l10n.paymentNotStarted,
        body: l10n.paymentNotStartedBody,
        primary: l10n.stateRetry,
        onPrimary: () => unawaited(_start()),
        secondary: widget.quoteId == null ? null : l10n.paymentBackToReview,
        onSecondary: _backToReview,
      ),
      _ => _Waiting(
        title: l10n.paymentConfirming,
        body: l10n.paymentConfirmingBody,
      ),
    };
  }
}

class _Waiting extends StatelessWidget {
  const _Waiting({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Column(
    key: const ValueKey('payment-confirming'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: UsaydSpace.s16,
    children: [
      // Still when the learner turned animations off.
      if (!MediaQuery.disableAnimationsOf(context))
        const Center(child: CircularProgressIndicator()),
      Semantics(
        liveRegion: true,
        child: InlineAlert(tone: AlertTone.info, title: title, body: body),
      ),
    ],
  );
}

class _Answer extends StatelessWidget {
  const _Answer({
    required this.tone,
    required this.title,
    required this.primary,
    required this.onPrimary,
    this.body,
    this.secondary,
    this.onSecondary,
    this.extra,
    this.onExtra,
    super.key,
  });

  final AlertTone tone;
  final String title;
  final String? body;
  final String primary;
  final VoidCallback onPrimary;
  final String? secondary;
  final VoidCallback? onSecondary;
  final String? extra;
  final VoidCallback? onExtra;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: UsaydSpace.s12,
    children: [
      Semantics(
        liveRegion: true,
        child: InlineAlert(tone: tone, title: title, body: body ?? ''),
      ),
      UsaydButton(
        key: const ValueKey('payment-primary'),
        label: primary,
        expand: true,
        onPressed: onPrimary,
      ),
      if (extra case final label?)
        UsaydButton(
          key: const ValueKey('payment-continue'),
          label: label,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: onExtra,
        ),
      if (secondary case final label?)
        UsaydButton(
          key: const ValueKey('payment-secondary'),
          label: label,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: onSecondary,
        ),
    ],
  );
}
