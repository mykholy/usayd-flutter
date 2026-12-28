part of '../consultation_mine_screen.dart';

class _ConsultationTile extends StatelessWidget {
  const _ConsultationTile({required this.consultation, required this.onCancel});

  final Consultation consultation;

  /// Null when the server does not allow cancelling.
  final VoidCallback? onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final fmt = context.fmt;
    final zone = consultation.learnerZoneId;
    final (label, tone) = switch (consultation.status) {
      ConsultationStatus.awaitingTeacher => (
        l10n.consultationStatusAwaiting,
        ChipTone.warn,
      ),
      ConsultationStatus.confirmed => (
        l10n.consultationStatusConfirmed,
        ChipTone.ok,
      ),
      ConsultationStatus.completed => (
        l10n.consultationStatusCompleted,
        ChipTone.neutral,
      ),
      ConsultationStatus.cancelled => (
        l10n.consultationStatusCancelled,
        ChipTone.err,
      ),
      ConsultationStatus.declined => (
        l10n.consultationStatusDeclined,
        ChipTone.err,
      ),
    };
    return UsaydCard(
      padding: const EdgeInsets.all(UsaydSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s6,
        children: [
          Text(
            consultation.teacherName,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          StatusChip(label: label, tone: tone),
          Text(
            '${fmt.longDate(consultation.startUtc, zone)} · '
            '${fmt.time(consultation.startUtc, zone)}',
            style: context.type.label,
          ),
          Text(
            '${consultationLength(context, consultation.minutes)} · '
            '${consultationMoney(context, consultation.price)}',
            style: context.type.bodyS.copyWith(color: c.tx2),
          ),
          if (consultation.question != null)
            Text(
              consultation.question!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.type.bodyS.copyWith(color: c.tx2),
            ),
          if (consultation.status == ConsultationStatus.confirmed)
            Text(
              l10n.consultationStartsIn,
              style: context.type.caption.copyWith(color: c.tx2),
            ),
          if (onCancel != null)
            UsaydButton(
              key: ValueKey('consultation-cancel-${consultation.id}'),
              label: l10n.consultationCancel,
              variant: UsaydButtonVariant.ghost,
              onPressed: onCancel,
            ),
        ],
      ),
    );
  }
}
