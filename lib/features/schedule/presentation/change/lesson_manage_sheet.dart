import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/base/dependency_injection.dart';
import '../../../../core/contracts/shared_views.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../shared/screen_state/cubit_state_view.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../domain/entities/lesson_change_entities.dart';
import '../../domain/repositories/lesson_change_repository.dart';
import '../view_models/lesson_manage_view_model.dart';
import 'cancel_lesson_flow.dart';
import 'change_format.dart';
import 'reschedule_flow.dart';

/// Opens “Manage lesson” for [entry] (USYD-781). What can be done comes from
/// the server; [onChanged] refreshes the Schedule after a change.
Future<void> showLessonManage(
  BuildContext context, {
  required LessonEntry entry,
  required String zoneId,
  required Future<void> Function() onChanged,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (_) =>
      LessonManageSheet(entry: entry, zoneId: zoneId, onChanged: onChanged),
);

enum _Stage { menu, cancel, move }

class LessonManageSheet extends StatefulWidget {
  const LessonManageSheet({
    super.key,
    required this.entry,
    required this.zoneId,
    required this.onChanged,
  });

  final LessonEntry entry;
  final String zoneId;
  final Future<void> Function() onChanged;

  @override
  State<LessonManageSheet> createState() => _LessonManageSheetState();
}

class _LessonManageSheetState extends State<LessonManageSheet> {
  late final viewModel = LessonManageViewModel(
    repository: sl<LessonChangeRepository>(),
    bookingId: widget.entry.booking.id,
  );
  var _stage = _Stage.menu;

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

  void _show(_Stage stage) => setState(() => _stage = stage);

  /// Back on the menu, with what the server says now.
  void _back() {
    _show(_Stage.menu);
    unawaited(viewModel.load());
  }

  Future<void> _changed() => widget.onChanged();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final booking = widget.entry.booking;
    return ContentSheet(
      child: Flexible(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s14,
            children: [
              Semantics(
                header: true,
                child: Text(
                  l10n.lessonManageTitle,
                  style: context.type.h3.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                context.when(booking.startAt, widget.zoneId),
                style: context.type.bodyS.copyWith(color: context.tokens.tx2),
              ),
              switch (_stage) {
                _Stage.menu => CubitStateView<LessonManage>(
                  cubit: viewModel.manage,
                  skeleton: SkeletonLayout.rows,
                  skeletonCount: 2,
                  onRetry: viewModel.load,
                  data: (m) => _ManageMenu(
                    manage: m,
                    zoneId: widget.zoneId,
                    onCancel: () => _show(_Stage.cancel),
                    onMove: () => _show(_Stage.move),
                  ),
                ),
                _Stage.cancel => CancelLessonFlow(
                  bookingId: booking.id,
                  onBack: _back,
                  onChanged: _changed,
                ),
                _Stage.move => RescheduleFlow(
                  bookingId: booking.id,
                  zoneId: widget.zoneId,
                  onBack: _back,
                  onChanged: _changed,
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}

/// What the server lets the learner do, and what it says happened.
class _ManageMenu extends StatelessWidget {
  const _ManageMenu({
    required this.manage,
    required this.zoneId,
    required this.onCancel,
    required this.onMove,
  });

  final LessonManage manage;
  final String zoneId;
  final VoidCallback onCancel;
  final VoidCallback onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = manage.outcomeNote;
    final request = manage.request;
    final any =
        manage.canCancel ||
        manage.canReschedule ||
        request != null ||
        note != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        if (note != null)
          InlineAlert(tone: AlertTone.info, title: context.loc(note)),
        if (request != null) _RequestAlert(request: request, zoneId: zoneId),
        if (manage.canReschedule)
          ListRow(
            key: const ValueKey('manage-move'),
            leadingIcon: UsaydIcons.calendarClock,
            title: l10n.lessonManageMove,
            onTap: onMove,
          ),
        if (manage.canCancel)
          ListRow(
            key: const ValueKey('manage-cancel'),
            leadingIcon: UsaydIcons.circleX,
            title: l10n.lessonManageCancel,
            onTap: onCancel,
          ),
        if (!any)
          Text(
            l10n.lessonManageNone,
            style: context.type.body.copyWith(color: context.tokens.tx2),
          ),
      ],
    );
  }
}

/// The state of a request to move the lesson, as the server reports it.
class _RequestAlert extends StatelessWidget {
  const _RequestAlert({required this.request, required this.zoneId});

  final RescheduleRequest request;
  final String zoneId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final (tone, title) = switch (request.status) {
      RescheduleRequestStatus.pending => (
        AlertTone.info,
        l10n.lessonRequestPending(
          context.when(request.requestedStartUtc, zoneId),
        ),
      ),
      RescheduleRequestStatus.approved => (
        AlertTone.ok,
        l10n.lessonRequestApproved,
      ),
      RescheduleRequestStatus.declined => (
        AlertTone.warn,
        l10n.lessonRequestDeclined,
      ),
      RescheduleRequestStatus.expired => (
        AlertTone.warn,
        l10n.lessonRequestExpired,
      ),
    };
    return InlineAlert(
      tone: tone,
      title: title,
      body: request.alternatives.isEmpty
          ? null
          : '${l10n.lessonRequestSuggested}: '
                '${request.alternatives.map((s) => context.when(s, zoneId)).join(l10n.commonSeparator)}',
    );
  }
}
