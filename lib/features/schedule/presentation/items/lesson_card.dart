part of '../schedule_screen.dart';

/// Agenda card: date leaf · time · programme (and teacher) · how to join.
class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.entry,
    required this.zoneId,
    required this.tone,
  });

  final LessonEntry entry;
  final String zoneId;
  final _LeafTone tone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final c = context.tokens;
    final booking = entry.booking;
    final start = booking.startAt;
    final end = booking.endAt;
    final time = end == null
        ? fmt.time(start, zoneId)
        : '${fmt.time(start, zoneId)} – ${fmt.time(end, zoneId)}';
    final program = entry.program;
    final teacher = entry.teacherName;
    final meta = switch ((program, teacher)) {
      (final p?, final t?) => l10n.todayLessonMeta(context.loc(p), t),
      (final p?, null) => context.loc(p),
      (null, final t?) => t,
      _ => null,
    };
    final join = switch (entry.joinMode) {
      JoinMode.embedded => (
        UsaydIcons.video,
        l10n.scheduleInApp,
        ChipTone.brand,
      ),
      JoinMode.external => (
        UsaydIcons.externalLink,
        l10n.scheduleExternal(entry.providerName ?? ''),
        ChipTone.neutral,
      ),
      null => null,
    };
    final past = tone == _LeafTone.past;
    return UsaydCard(
      padding: const EdgeInsets.all(UsaydSpace.s12),
      child: MergeSemantics(
        child: Row(
          spacing: UsaydSpace.s14,
          children: [
            _DateLeaf(start: start, zoneId: zoneId, tone: tone),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: UsaydSpace.s4,
                children: [
                  Text(
                    time,
                    style: context.type.title.copyWith(
                      color: past ? c.tx2 : c.tx,
                    ),
                  ),
                  if (meta != null)
                    Text(
                      meta,
                      style: context.type.bodyS.copyWith(color: c.tx2),
                    ),
                  if (join case (final icon, final label, final chipTone))
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: UsaydSpace.s2,
                      ),
                      child: StatusChip(
                        icon: icon,
                        label: label,
                        tone: past ? ChipTone.neutral : chipTone,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
