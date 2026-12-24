import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/contracts/api_contract.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/learner_ref.dart';
import '../domain/entities/refund_entities.dart';
import 'plan_money.dart';
import 'refund_tracking.dart';
import 'view_models/refund_view_model.dart';

part 'items/refund_choose.dart';
part 'items/refund_review.dart';

/// Opens “Request a refund” for one payment (USYD-782). [onChanged] runs
/// after a request was made, so the screen can show where it is.
Future<void> showRefundSheet(
  BuildContext context, {
  required String paymentId,
  required String zone,
  required Future<void> Function() onChanged,
  required LearnerRef? learner,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (_) => RefundSheet(
    paymentId: paymentId,
    zone: zone,
    onChanged: onChanged,
    learner: learner,
  ),
);

class RefundSheet extends StatefulWidget {
  const RefundSheet({
    super.key,
    required this.paymentId,
    required this.zone,
    required this.onChanged,
    required this.learner,
  });

  final String paymentId;
  final String zone;
  final Future<void> Function() onChanged;
  final LearnerRef? learner;

  @override
  State<RefundSheet> createState() => _RefundSheetState();
}

class _RefundSheetState extends State<RefundSheet> {
  late final viewModel = sl<RefundViewModel>(
    param1: widget.paymentId,
    param2: widget.learner?.id,
  );
  final _note = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.start());
  }

  @override
  void dispose() {
    _note.dispose();
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    await viewModel.confirm();
    final p = viewModel.phase.state.data;
    if (p == RefundPhase.done || p == RefundPhase.tracking) {
      await widget.onChanged();
    }
  }

  void _support(BuildContext context) {
    Navigator.of(context).pop();
    unawaited(context.push(AppRoute.web(WebDestination.support)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void close() => Navigator.of(context).pop();
    return ContentSheet(
      child: Flexible(
        child: SingleChildScrollView(
          child:
              BlocBuilder<
                GenericCubit<RefundPhase>,
                GenericCubitState<RefundPhase>
              >(
                bloc: viewModel.phase,
                builder: (context, state) => switch (state.data) {
                  RefundPhase.loading => const Padding(
                    padding: EdgeInsets.all(UsaydSpace.s24),
                    child: Center(child: CircularProgressIndicator.adaptive()),
                  ),
                  RefundPhase.choose || RefundPhase.previewing => _Choose(
                    viewModel: viewModel,
                    note: _note,
                    busy: state.data == RefundPhase.previewing,
                  ),
                  RefundPhase.review ||
                  RefundPhase.submitting ||
                  RefundPhase.changed => _Review(
                    preview: viewModel.preview.state.data!,
                    changed: state.data == RefundPhase.changed,
                    busy: state.data == RefundPhase.submitting,
                    onConfirm: () => unawaited(_confirm()),
                    onAcknowledge: viewModel.acknowledgeChange,
                    onEdit: viewModel.edit,
                  ),
                  RefundPhase.done => _Outcome(
                    tone: AlertTone.ok,
                    title: l10n.refundDone,
                    request: viewModel.request.state.data,
                    zone: widget.zone,
                    action: l10n.commonClose,
                    onAction: close,
                  ),
                  RefundPhase.tracking => _Outcome(
                    request: viewModel.request.state.data,
                    zone: widget.zone,
                    action: l10n.commonClose,
                    onAction: close,
                  ),
                  RefundPhase.notEligible => _Outcome(
                    tone: AlertTone.info,
                    title: l10n.refundNotEligibleTitle,
                    body: viewModel.form.state.data?.notEligibleReason,
                    zone: widget.zone,
                    action: l10n.billingContactSupport,
                    onAction: () => _support(context),
                    second: l10n.commonClose,
                    onSecond: close,
                  ),
                  RefundPhase.guardianOnly => _Outcome(
                    tone: AlertTone.info,
                    title: l10n.refundGuardianOnly,
                    zone: widget.zone,
                    action: l10n.billingContactSupport,
                    onAction: () => _support(context),
                    second: l10n.commonClose,
                    onSecond: close,
                  ),
                  RefundPhase.failed => _Outcome(
                    tone: AlertTone.err,
                    title: viewModel.form.state.data == null
                        ? l10n.refundLoadFailed
                        : l10n.refundFailed,
                    zone: widget.zone,
                    action: l10n.stateRetry,
                    onAction: () => unawaited(viewModel.retry()),
                    second: l10n.commonCancel,
                    onSecond: close,
                  ),
                },
              ),
        ),
      ),
    );
  }
}

/// A result with one or two actions.
class _Outcome extends StatelessWidget {
  const _Outcome({
    required this.zone,
    required this.action,
    required this.onAction,
    this.tone,
    this.title,
    this.body,
    this.request,
    this.second,
    this.onSecond,
  });

  final AlertTone? tone;
  final String? title;
  final LocalizedText? body;
  final RefundRequest? request;
  final String zone;
  final String action;
  final VoidCallback onAction;
  final String? second;
  final VoidCallback? onSecond;

  @override
  Widget build(BuildContext context) {
    final r = request;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        if (title != null) InlineAlert(title: title!, tone: tone!),
        if (body != null) Text(context.loc(body!), style: context.type.body),
        if (r != null) RefundTracking(request: r, zone: zone),
        UsaydButton(label: action, expand: true, onPressed: onAction),
        if (second != null)
          UsaydButton(
            label: second!,
            variant: UsaydButtonVariant.secondary,
            expand: true,
            onPressed: onSecond,
          ),
      ],
    );
  }
}
