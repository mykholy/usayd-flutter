part of '../schedule_screen.dart';

/// Agenda card: date leaf · start time · status · programme and
/// teacher · how to join, then (upcoming only) the join footer.
class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.entry,
    required this.zoneId,
    required this.tone,
    required this.viewModel,
  });

  final LessonEntry entry;
  final String zoneId;
  final _LeafTone tone;
  final ScheduleViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final booking = entry.booking;
    final upcoming = tone != _LeafTone.past;
    final joinable = upcoming && booking.status != BookingStatus.cancelled;
    final open = joinable && viewModel.canJoin(entry);
    return UsaydCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(UsaydSpace.s14),
            child: MergeSemantics(
              child: _LessonDetails(
                entry: entry,
                zoneId: zoneId,
                tone: tone,
                open: open,
              ),
            ),
          ),
          if (joinable) ...[
            Container(height: UsaydSize.hairline, color: c.line),
            Padding(
              padding: const EdgeInsets.all(UsaydSpace.s12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s6,
                children: [
                  _JoinFooter(entry: entry, open: open, viewModel: viewModel),
                  if (_ManageLink.shows(context))
                    _ManageLink(
                      entry: entry,
                      zoneId: zoneId,
                      viewModel: viewModel,
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _LessonDetails extends StatelessWidget {
  const _LessonDetails({
    required this.entry,
    required this.zoneId,
    required this.tone,
    required this.open,
  });

  final LessonEntry entry;
  final String zoneId;
  final _LeafTone tone;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final c = context.tokens;
    final booking = entry.booking;
    final start = booking.startAt;
    final end = booking.endAt;
    final past = tone == _LeafTone.past;
    // Start time only: the duration chip carries the length.
    final time = fmt.time(start, zoneId);
    final program = entry.program;
    final teacher = entry.teacherName;
    final meta = switch ((program, teacher)) {
      (final p?, final t?) => l10n.todayLessonMeta(context.loc(p), t),
      (final p?, null) => context.loc(p),
      (null, final t?) => t,
      _ => null,
    };
    final join = switch (entry.joinMode) {
      JoinMode.embedded => (UsaydIcons.video, l10n.scheduleInApp),
      JoinMode.external => (
        UsaydIcons.externalLink,
        l10n.scheduleExternal(entry.providerName ?? ''),
      ),
      null => null,
    };
    final (statusIcon, statusLabel, statusTone) = _status(l10n, booking.status);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: UsaydSpace.s14,
      children: [
        _DateLeaf(start: start, zoneId: zoneId, tone: tone),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s6,
            children: [
              // Time and status share a line; at large text sizes the
              // status moves below instead of squeezing.
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: UsaydSpace.s8,
                  runSpacing: UsaydSpace.s6,
                  children: [
                    Text(
                      time,
                      style: context.type.title.copyWith(
                        color: past ? c.tx2 : c.tx,
                      ),
                    ),
                    StatusChip(
                      icon: statusIcon,
                      label: statusLabel,
                      tone: statusTone,
                    ),
                  ],
                ),
              ),
              if (meta != null)
                Text(meta, style: context.type.bodyS.copyWith(color: c.tx2)),
              Wrap(
                spacing: UsaydSpace.s6,
                runSpacing: UsaydSpace.s6,
                children: [
                  if (open)
                    StatusChip(
                      icon: UsaydIcons.radio,
                      label: l10n.scheduleJoinOpen,
                      tone: ChipTone.ok,
                    ),
                  if (end != null)
                    StatusChip(
                      icon: UsaydIcons.timer,
                      label: l10n.scheduleDuration(
                        fmt.count(end.difference(start).inMinutes),
                      ),
                    ),
                  if (join case (final icon, final label))
                    StatusChip(
                      icon: icon,
                      label: label,
                      tone: past ? ChipTone.neutral : ChipTone.brand,
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static (IconData, String, ChipTone) _status(
    AppLocalizations l10n,
    BookingStatus status,
  ) => switch (status) {
    BookingStatus.reserved => (
      UsaydIcons.hourglass,
      l10n.scheduleStatusReserved,
      ChipTone.info,
    ),
    BookingStatus.confirmed => (
      UsaydIcons.circleCheck,
      l10n.scheduleStatusConfirmed,
      ChipTone.ok,
    ),
    BookingStatus.reschedulePending => (
      UsaydIcons.calendarClock,
      l10n.scheduleStatusReschedule,
      ChipTone.warn,
    ),
    BookingStatus.cancelled => (
      UsaydIcons.circleX,
      l10n.scheduleStatusCancelled,
      ChipTone.err,
    ),
    BookingStatus.completed => (
      UsaydIcons.circleCheck,
      l10n.scheduleStatusCompleted,
      ChipTone.ok,
    ),
    BookingStatus.disputed => (
      UsaydIcons.info,
      l10n.scheduleStatusDisputed,
      ChipTone.warn,
    ),
  };
}

/// Join footer: a live lamp button inside the window (ten minutes before →
/// end); otherwise disabled, saying when it opens or that time is over.
class _JoinFooter extends StatelessWidget {
  const _JoinFooter({
    required this.entry,
    required this.open,
    required this.viewModel,
  });

  final LessonEntry entry;
  final bool open;
  final ScheduleViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final booking = entry.booking;
    final lessonId = booking.lessonId ?? booking.id;
    final reason = open
        ? null
        : viewModel.hasEnded(entry)
        ? l10n.scheduleEnded
        : l10n.scheduleJoinOpensAt(
            context.fmt.time(
              JoinWindow.opensAt(booking),
              booking.timezone ?? 'UTC',
            ),
          );
    return UsaydButton(
      label: l10n.scheduleJoin,
      icon: open ? UsaydIcons.video : UsaydIcons.lockKeyhole,
      variant: open ? UsaydButtonVariant.accent : UsaydButtonVariant.secondary,
      expand: true,
      disabledReason: reason,
      onPressed: () => context.push(AppRoute.classroom(lessonId)),
    );
  }
}
