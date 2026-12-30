import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/base/dependency_injection.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/config/feature_flags.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/routing/app_route.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../domain/entities/lesson_change_entities.dart';
import '../../domain/repositories/lesson_change_repository.dart';
import '../view_models/cancel_lesson_view_model.dart';
import 'change_loading.dart';

/// Cancel a lesson (USYD-781): the server says what happens to the credit,
/// the learner confirms exactly that. Nothing is cancelled until then, and a
/// cancelled lesson cannot be brought back — it can be booked again.
class CancelLessonFlow extends StatefulWidget {
  const CancelLessonFlow({
    super.key,
    required this.bookingId,
    required this.onBack,
    required this.onChanged,
  });

  final String bookingId;
  final VoidCallback onBack;
  final Future<void> Function() onChanged;

  @override
  State<CancelLessonFlow> createState() => _CancelLessonFlowState();
}

class _CancelLessonFlowState extends State<CancelLessonFlow> {
  late final viewModel = CancelLessonViewModel(
    repository: sl<LessonChangeRepository>(),
    bookingId: widget.bookingId,
  );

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
    if (viewModel.phase.state.data == CancelPhase.done) {
      await widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<
      GenericCubit<CancelPhase>,
      GenericCubitState<CancelPhase>
    >(
      bloc: viewModel.phase,
      builder: (context, state) => switch (state.data) {
        CancelPhase.loading => const ChangeLoading(),
        CancelPhase.failed => _Failed(
          onRetry: () => unawaited(viewModel.retry()),
          onBack: widget.onBack,
        ),
        CancelPhase.done => _Done(
          outcome: viewModel.result.state.data!.outcome,
        ),
        _ => _Review(
          preview: viewModel.preview.state.data!,
          changed: state.data == CancelPhase.outcomeChanged,
          busy: state.data == CancelPhase.submitting,
          onConfirm: () => unawaited(_confirm()),
          onKeep: widget.onBack,
          onAcknowledge: viewModel.acknowledgeChange,
        ),
      },
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({
    required this.preview,
    required this.changed,
    required this.busy,
    required this.onConfirm,
    required this.onKeep,
    required this.onAcknowledge,
  });

  final CancelPreview preview;
  final bool changed;
  final bool busy;
  final VoidCallback onConfirm;
  final VoidCallback onKeep;
  final VoidCallback onAcknowledge;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final used = preview.outcome == CreditOutcome.used;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.lessonCancelTitle,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
        if (changed)
          InlineAlert(tone: AlertTone.warn, title: l10n.lessonCancelChanged),
        InlineAlert(
          tone: used ? AlertTone.warn : AlertTone.ok,
          title: used ? l10n.lessonCancelUsed : l10n.lessonCancelReturned,
          body: preview.explain == null ? null : context.loc(preview.explain!),
        ),
        Text(
          l10n.lessonCancelNoUndo,
          style: context.type.bodyS.copyWith(color: context.tokens.tx2),
        ),
        if (changed)
          UsaydButton(
            label: l10n.commonConfirm,
            expand: true,
            onPressed: onAcknowledge,
          )
        else
          UsaydButton(
            label: l10n.lessonManageCancel,
            variant: UsaydButtonVariant.danger,
            expand: true,
            loading: busy,
            onPressed: busy ? null : onConfirm,
          ),
        UsaydButton(
          label: l10n.lessonCancelKeep,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: busy ? null : onKeep,
        ),
      ],
    );
  }
}

class _Failed extends StatelessWidget {
  const _Failed({required this.onRetry, required this.onBack});

  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        InlineAlert(tone: AlertTone.err, title: l10n.lessonCancelFailed),
        UsaydButton(label: l10n.stateRetry, expand: true, onPressed: onRetry),
        UsaydButton(
          label: l10n.lessonCancelKeep,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: onBack,
        ),
      ],
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.outcome});

  final CreditOutcome outcome;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        InlineAlert(
          tone: AlertTone.ok,
          title: outcome == CreditOutcome.returned
              ? l10n.lessonCancelDoneReturned
              : l10n.lessonCancelDoneUsed,
        ),
        UsaydButton(
          label: l10n.lessonCancelBookAgain,
          icon: UsaydIcons.calendarPlus,
          expand: true,
          onPressed: () {
            final router = GoRouter.of(context);
            Navigator.of(context).pop();
            unawaited(
              router.push(
                sl<FeatureFlags>().bookingV1
                    ? AppRoute.teachers
                    : AppRoute.web(WebDestination.booking),
              ),
            );
          },
        ),
        UsaydButton(
          label: l10n.commonClose,
          variant: UsaydButtonVariant.secondary,
          expand: true,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
