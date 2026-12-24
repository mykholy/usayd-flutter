import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/learner_ref.dart';
import '../domain/entities/renewal_entities.dart';
import '../domain/repositories/renewal_repository.dart';
import 'plan_money.dart';
import 'view_models/auto_renew_view_model.dart';

/// Opens the confirmation for switching auto-renew (USYD-780). [enable] is
/// what the learner asked for; [onChanged] refreshes the screen after the
/// server confirmed.
Future<void> showAutoRenewSheet(
  BuildContext context, {
  required String subscriptionId,
  required bool enable,
  required Future<void> Function() onChanged,
  required LearnerRef? learner,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (_) => AutoRenewSheet(
    subscriptionId: subscriptionId,
    enable: enable,
    onChanged: onChanged,
    learner: learner,
  ),
);

class AutoRenewSheet extends StatefulWidget {
  const AutoRenewSheet({
    super.key,
    required this.subscriptionId,
    required this.enable,
    required this.onChanged,
    required this.learner,
  });

  final String subscriptionId;
  final bool enable;
  final Future<void> Function() onChanged;
  final LearnerRef? learner;

  @override
  State<AutoRenewSheet> createState() => _AutoRenewSheetState();
}

class _AutoRenewSheetState extends State<AutoRenewSheet> {
  late final viewModel = AutoRenewViewModel(
    repository: sl<RenewalRepository>(),
    subscriptionId: widget.subscriptionId,
    enable: widget.enable,
    learnerId: widget.learner?.id,
  );

  /// Consent is given for one preview: a changed one needs it again.
  var _agreed = false;

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.start());
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    await viewModel.confirm();
    if (viewModel.phase.state.data == AutoRenewPhase.done) {
      await widget.onChanged();
    }
    if (viewModel.phase.state.data == AutoRenewPhase.changed) {
      setState(() => _agreed = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enable = widget.enable;
    return ContentSheet(
      child: Flexible(
        child: SingleChildScrollView(
          child:
              BlocBuilder<
                GenericCubit<AutoRenewPhase>,
                GenericCubitState<AutoRenewPhase>
              >(
                bloc: viewModel.phase,
                builder: (context, state) => switch (state.data) {
                  AutoRenewPhase.loading => const Padding(
                    padding: EdgeInsets.all(UsaydSpace.s24),
                    child: Center(child: CircularProgressIndicator.adaptive()),
                  ),
                  AutoRenewPhase.done => _Outcome(
                    tone: AlertTone.ok,
                    title: enable ? l10n.renewalDoneOn : l10n.renewalDoneOff,
                    action: l10n.commonClose,
                    onAction: () => Navigator.of(context).pop(),
                  ),
                  AutoRenewPhase.failed => _Outcome(
                    tone: AlertTone.err,
                    title: l10n.renewalFailed,
                    action: l10n.stateRetry,
                    onAction: () => unawaited(viewModel.retry()),
                    second: l10n.commonCancel,
                    onSecond: () => Navigator.of(context).pop(),
                  ),
                  _ => _Review(
                    preview: viewModel.preview.state.data!,
                    changed: state.data == AutoRenewPhase.changed,
                    busy: state.data == AutoRenewPhase.submitting,
                    agreed: _agreed,
                    onAgree: (v) => setState(() => _agreed = v),
                    onConfirm: () => unawaited(_confirm()),
                    onAcknowledge: viewModel.acknowledgeChange,
                  ),
                },
              ),
        ),
      ),
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({
    required this.preview,
    required this.changed,
    required this.busy,
    required this.agreed,
    required this.onAgree,
    required this.onConfirm,
    required this.onAcknowledge,
  });

  final AutoRenewPreview preview;
  final bool changed;
  final bool busy;
  final bool agreed;
  final ValueChanged<bool> onAgree;
  final VoidCallback onConfirm;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final enable = preview.enable;
    final price = preview.price;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        Semantics(
          header: true,
          child: Text(
            enable ? l10n.renewalOnTitle : l10n.renewalOffTitle,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (changed)
          InlineAlert(tone: AlertTone.warn, title: l10n.renewalChanged),
        Text(context.loc(preview.explain), style: context.type.body),
        if (enable && price != null && !changed)
          ConsentCheckbox(
            key: const ValueKey('renewal-consent'),
            label: l10n.renewalConsent(price.text(context)),
            value: agreed,
            onChanged: onAgree,
          ),
        if (changed)
          UsaydButton(
            label: l10n.commonConfirm,
            expand: true,
            onPressed: onAcknowledge,
          )
        else
          UsaydButton(
            key: const ValueKey('renewal-confirm'),
            label: enable ? l10n.renewalOnConfirm : l10n.renewalOffConfirm,
            variant: enable
                ? UsaydButtonVariant.primary
                : UsaydButtonVariant.danger,
            expand: true,
            loading: busy,
            onPressed: busy || (enable && !agreed) ? null : onConfirm,
          ),
        UsaydButton(
          label: l10n.commonCancel,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _Outcome extends StatelessWidget {
  const _Outcome({
    required this.tone,
    required this.title,
    required this.action,
    required this.onAction,
    this.second,
    this.onSecond,
  });

  final AlertTone tone;
  final String title;
  final String action;
  final VoidCallback onAction;
  final String? second;
  final VoidCallback? onSecond;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: UsaydSpace.s12,
    children: [
      InlineAlert(tone: tone, title: title),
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
