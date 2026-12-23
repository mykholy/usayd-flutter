import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/base/dependency_injection.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/common/clock.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../domain/repositories/lesson_change_repository.dart';
import '../view_models/reschedule_view_model.dart';
import 'change_format.dart';
import 'change_loading.dart';
import 'slot_picker.dart';

/// Move a lesson to another time with the same teacher (USYD-781). The times
/// and both zones are the server's. The lesson stays where it is until the
/// server confirms; when the teacher must approve, a request is sent.
class RescheduleFlow extends StatefulWidget {
  const RescheduleFlow({
    super.key,
    required this.bookingId,
    required this.zoneId,
    required this.onBack,
    required this.onChanged,
  });

  final String bookingId;
  final String zoneId;
  final VoidCallback onBack;
  final Future<void> Function() onChanged;

  @override
  State<RescheduleFlow> createState() => _RescheduleFlowState();
}

class _RescheduleFlowState extends State<RescheduleFlow> {
  late final viewModel = RescheduleViewModel(
    repository: sl<LessonChangeRepository>(),
    clock: sl<Clock>(),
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
    final phase = viewModel.phase.state.data;
    if (phase == ReschedulePhase.confirmed ||
        phase == ReschedulePhase.requested) {
      await widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      GenericCubit<ReschedulePhase>,
      GenericCubitState<ReschedulePhase>
    >(
      bloc: viewModel.phase,
      builder: (context, state) => switch (state.data) {
        ReschedulePhase.loading => const ChangeLoading(),
        ReschedulePhase.noRoom => _Notice(
          tone: AlertTone.info,
          title: l10n.lessonMoveNoRoom,
          action: l10n.lessonCancelKeep,
          onAction: widget.onBack,
        ),
        ReschedulePhase.failed => _Notice(
          tone: AlertTone.err,
          title: l10n.lessonMoveFailed,
          action: l10n.stateRetry,
          onAction: () => unawaited(viewModel.retry()),
          second: l10n.lessonCancelKeep,
          onSecond: widget.onBack,
        ),
        ReschedulePhase.confirmed => _Notice(
          tone: AlertTone.ok,
          title: l10n.lessonMoveDone(
            context.when(
              viewModel.result.state.data!.newStartUtc!,
              widget.zoneId,
            ),
          ),
          action: l10n.commonClose,
          onAction: () => Navigator.of(context).pop(),
        ),
        ReschedulePhase.requested => _Notice(
          tone: AlertTone.info,
          title: l10n.lessonMoveRequested,
          action: l10n.commonClose,
          onAction: () => Navigator.of(context).pop(),
        ),
        _ => _Times(
          viewModel: viewModel,
          zoneId: widget.zoneId,
          busy: state.data == ReschedulePhase.submitting,
          onConfirm: () => unawaited(_confirm()),
          onBack: widget.onBack,
        ),
      },
    );
  }
}

class _Times extends StatelessWidget {
  const _Times({
    required this.viewModel,
    required this.zoneId,
    required this.busy,
    required this.onConfirm,
    required this.onBack,
  });

  final RescheduleViewModel viewModel;
  final String zoneId;
  final bool busy;
  final VoidCallback onConfirm;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final options = viewModel.options.state.data!;
    final fmt = context.fmt;
    return BlocBuilder<GenericCubit<DateTime?>, GenericCubitState<DateTime?>>(
      bloc: viewModel.selected,
      builder: (context, sel) {
        final chosen = sel.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.lessonMoveTitle,
                style: context.type.title.copyWith(fontWeight: FontWeight.w800),
              ),
            ),
            if (options.note != null)
              InlineAlert(
                tone: AlertTone.info,
                title: context.loc(options.note!),
              ),
            BlocBuilder<
              GenericCubit<Set<DateTime>>,
              GenericCubitState<Set<DateTime>>
            >(
              bloc: viewModel.taken,
              builder: (context, taken) => taken.data.isEmpty
                  ? const SizedBox.shrink()
                  : InlineAlert(
                      tone: AlertTone.warn,
                      title: l10n.lessonMoveTaken,
                    ),
            ),
            Text(
              l10n.lessonMoveYourZone(options.learnerZoneId),
              style: context.type.bodyS.copyWith(color: context.tokens.tx2),
            ),
            SlotPicker(
              slots: options.slots,
              zoneId: zoneId,
              selected: chosen,
              onSelect: viewModel.select,
            ),
            if (chosen != null) ...[
              Text(
                l10n.lessonMoveTeacherTime(
                  '${fmt.time(chosen, options.teacherZoneId)} '
                  '(${fmt.offsetLabel(chosen, options.teacherZoneId)})',
                ),
                style: context.type.bodyS.copyWith(color: context.tokens.tx2),
              ),
              UsaydButton(
                label: options.needsApproval
                    ? l10n.lessonMoveSend
                    : l10n.lessonMoveConfirm,
                expand: true,
                loading: busy,
                onPressed: busy ? null : onConfirm,
              ),
            ],
            UsaydButton(
              label: l10n.lessonCancelKeep,
              variant: UsaydButtonVariant.secondary,
              expand: true,
              onPressed: busy ? null : onBack,
            ),
          ],
        );
      },
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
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
