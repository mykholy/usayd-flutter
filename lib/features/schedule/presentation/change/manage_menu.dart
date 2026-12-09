import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../domain/entities/lesson_change_entities.dart';
import 'change_format.dart';

/// What the server lets the learner do, and what it says happened.
class ManageMenu extends StatelessWidget {
  const ManageMenu({
    super.key,
    required this.manage,
    required this.zoneId,
    required this.onCancel,
    required this.onMove,
    required this.onMakeup,
  });

  final LessonManage manage;
  final String zoneId;
  final VoidCallback onCancel;
  final VoidCallback onMove;
  final VoidCallback onMakeup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = manage.outcomeNote;
    final request = manage.request;
    final any =
        manage.canCancel ||
        manage.canReschedule ||
        manage.makeupOfferId != null ||
        request != null ||
        note != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        if (note != null)
          InlineAlert(tone: AlertTone.info, title: context.loc(note)),
        if (request != null) _RequestAlert(request: request, zoneId: zoneId),
        if (manage.makeupOfferId != null)
          ListRow(
            key: const ValueKey('manage-makeup'),
            leadingIcon: UsaydIcons.calendarPlus,
            title: l10n.lessonManageMakeup,
            onTap: onMakeup,
          ),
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
