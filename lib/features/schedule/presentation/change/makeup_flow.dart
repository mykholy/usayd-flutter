import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/base/dependency_injection.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/design_system/design_system.dart';
import '../../domain/repositories/lesson_change_repository.dart';
import '../view_models/makeup_view_model.dart';
import 'change_format.dart';
import 'change_loading.dart';
import 'slot_picker.dart';

/// A makeup lesson after a teacher absence or a platform cancel (USYD-781,
/// USYD-153). The credit is already back: book a time with it, or keep it.
class MakeupFlow extends StatefulWidget {
  const MakeupFlow({
    super.key,
    required this.offerId,
    required this.zoneId,
    required this.onBack,
    required this.onChanged,
  });

  final String offerId;
  final String zoneId;
  final VoidCallback onBack;
  final Future<void> Function() onChanged;

  @override
  State<MakeupFlow> createState() => _MakeupFlowState();
}

class _MakeupFlowState extends State<MakeupFlow> {
  late final viewModel = MakeupViewModel(
    repository: sl<LessonChangeRepository>(),
    offerId: widget.offerId,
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

  Future<void> _run(Future<void> Function() action) async {
    await action();
    final phase = viewModel.phase.state.data;
    if (phase == MakeupPhase.booked || phase == MakeupPhase.kept) {
      await widget.onChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    void close() => Navigator.of(context).pop();
    return BlocBuilder<
      GenericCubit<MakeupPhase>,
      GenericCubitState<MakeupPhase>
    >(
      bloc: viewModel.phase,
      builder: (context, state) => switch (state.data) {
        MakeupPhase.loading => const ChangeLoading(),
        MakeupPhase.expired => _Notice(
          tone: AlertTone.warn,
          title: l10n.makeupExpired,
          action: l10n.commonClose,
          onAction: close,
        ),
        MakeupPhase.kept => _Notice(
          tone: AlertTone.ok,
          title: l10n.makeupKept,
          action: l10n.commonClose,
          onAction: close,
        ),
        MakeupPhase.booked => _Notice(
          tone: AlertTone.ok,
          title: l10n.makeupBooked(
            context.when(viewModel.bookedAt.state.data!, widget.zoneId),
          ),
          action: l10n.commonClose,
          onAction: close,
        ),
        MakeupPhase.failed => _Notice(
          tone: AlertTone.err,
          title: l10n.makeupFailed,
          action: l10n.stateRetry,
          onAction: () => unawaited(viewModel.retry()),
        ),
        _ => _Offer(
          viewModel: viewModel,
          zoneId: widget.zoneId,
          busy: state.data == MakeupPhase.submitting,
          onBook: () => unawaited(_run(viewModel.accept)),
          onKeep: () => unawaited(_run(viewModel.keepCredit)),
          onBack: widget.onBack,
        ),
      },
    );
  }
}

class _Offer extends StatelessWidget {
  const _Offer({
    required this.viewModel,
    required this.zoneId,
    required this.busy,
    required this.onBook,
    required this.onKeep,
    required this.onBack,
  });

  final MakeupViewModel viewModel;
  final String zoneId;
  final bool busy;
  final VoidCallback onBook;
  final VoidCallback onKeep;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final offer = viewModel.offer.state.data!;
    final muted = context.type.bodyS.copyWith(color: context.tokens.tx2);
    return BlocBuilder<GenericCubit<DateTime?>, GenericCubitState<DateTime?>>(
      bloc: viewModel.selected,
      builder: (context, sel) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.makeupTitle,
              style: context.type.title.copyWith(fontWeight: FontWeight.w800),
            ),
          ),
          Text(l10n.makeupBody, style: context.type.body),
          Text(
            l10n.makeupEnds(context.when(offer.expiresAtUtc, zoneId)),
            style: muted,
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
          Text(l10n.lessonMoveYourZone(offer.learnerZoneId), style: muted),
          SlotPicker(
            slots: offer.slots,
            zoneId: zoneId,
            selected: sel.data,
            onSelect: viewModel.select,
          ),
          if (sel.data != null)
            UsaydButton(
              label: l10n.makeupBook,
              expand: true,
              loading: busy,
              onPressed: busy ? null : onBook,
            ),
          UsaydButton(
            label: l10n.makeupKeep,
            variant: UsaydButtonVariant.secondary,
            expand: true,
            onPressed: busy ? null : onKeep,
          ),
          UsaydButton(
            label: l10n.commonBack,
            variant: UsaydButtonVariant.ghost,
            expand: true,
            onPressed: busy ? null : onBack,
          ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({
    required this.tone,
    required this.title,
    required this.action,
    required this.onAction,
  });

  final AlertTone tone;
  final String title;
  final String action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: UsaydSpace.s12,
    children: [
      InlineAlert(tone: tone, title: title),
      UsaydButton(label: action, expand: true, onPressed: onAction),
    ],
  );
}
