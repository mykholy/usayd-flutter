import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../core/common/idempotency_key.dart';
import '../../../core/common/models/failure.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../auth/presentation/child_account.dart';
import '../domain/entities/result_appeal.dart';
import '../domain/repositories/appeal_repository.dart';

/// What was read: an appeal, or none yet.
typedef _Loaded = ({ResultAppeal? appeal});

/// UX-LEARNER-025 · /competition-appeal (USYD-762,
/// `competition_native_v1`). A child appeals through the guardian (O-04).
class AppealScreen extends StatefulWidget {
  const AppealScreen({super.key});

  @override
  State<AppealScreen> createState() => _AppealScreenState();
}

class _AppealScreenState extends State<AppealScreen> {
  final AppealRepository repository = sl();
  final GenericCubit<_Loaded?> loaded = GenericCubit(null);
  final _details = TextEditingController();
  AppealReason? reason;
  bool sending = false;

  /// One key per wording, so a retry never sends twice.
  String _key = newIdempotencyKey();
  String? _keyFor;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _details.dispose();
    loaded.close();
    super.dispose();
  }

  Future<void> _load() =>
      loaded.load(() async => (appeal: await repository.getAppeal()));

  Future<void> _send() async {
    final chosen = reason;
    final details = _details.text.trim();
    final toast = context.toast;
    final l10n = context.l10n;
    if (chosen == null || details.isEmpty) {
      return toast.error(l10n.appealFill);
    }
    final confirmed = await ConfirmDialog.show(
      context,
      title: l10n.appealConfirm,
      confirmLabel: l10n.appealSend,
    );
    if (!confirmed || !mounted || sending) return;
    final decision = '${chosen.name}|$details';
    if (_keyFor != decision) {
      _key = newIdempotencyKey();
      _keyFor = decision;
    }
    setState(() => sending = true);
    try {
      final appeal = await repository.send(
        reason: chosen,
        details: details,
        idempotencyKey: _key,
      );
      if (mounted) loaded.onUpdateData((appeal: appeal));
    } on Failure {
      if (mounted) toast.error(l10n.appealNotSent);
    }
    if (mounted) setState(() => sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-LEARNER-025',
      header: NightHeader(
        title: l10n.compRequestReview,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.competition),
      ),
      body: context.isChildAccount
          ? InlineAlert(title: l10n.appealAskGuardian)
          : CubitStateView<_Loaded>(
              cubit: loaded,
              onRetry: () => unawaited(_load()),
              data: (value) => value.appeal == null
                  ? _form(context)
                  : _timeline(context, value.appeal!),
            ),
    );
  }

  Widget _form(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        const SampleDataTag(),
        Text(l10n.appealReasonTitle, style: context.type.h3),
        for (final r in AppealReason.values)
          UsaydButton(
            key: ValueKey('reason-${r.name}'),
            label: l10n.appealReason(r.name),
            icon: reason == r ? UsaydIcons.badgeCheck : null,
            variant: reason == r
                ? UsaydButtonVariant.accent
                : UsaydButtonVariant.secondary,
            expand: true,
            onPressed: () => setState(() => reason = r),
          ),
        UsaydTextField(
          label: l10n.appealDetails,
          controller: _details,
          maxLines: 5,
          keyboardType: TextInputType.multiline,
        ),
        UsaydButton(
          label: l10n.appealSend,
          size: UsaydButtonSize.lg,
          expand: true,
          loading: sending,
          onPressed: sending ? null : () => unawaited(_send()),
        ),
      ],
    );
  }

  Widget _timeline(BuildContext context, ResultAppeal appeal) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        const SampleDataTag(),
        Text(l10n.appealReason(appeal.reason.name), style: context.type.h3),
        for (final stage in AppealStage.values)
          InlineAlert(
            tone: stage.index <= appeal.stage.index
                ? AlertTone.ok
                : AlertTone.info,
            title: l10n.appealStage(stage.name),
            body: stage.index <= appeal.stage.index
                ? l10n.appealReached
                : l10n.appealWaiting,
          ),
      ],
    );
  }
}
