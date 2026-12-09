part of '../schedule_screen.dart';

/// Under the details: the join button for a lesson that can still be
/// joined, and “Manage lesson” (USYD-781, behind `lessonChangesV1`).
///
/// What a learner may change is the server's call, so the link shows on
/// every upcoming lesson and on a cancelled one (where a makeup offer may
/// wait). Kids have no Schedule route (a child's cancel needs a guardian,
/// undecided — O-04).
class _CardFooter extends StatelessWidget {
  const _CardFooter({
    required this.entry,
    required this.zoneId,
    required this.joinable,
    required this.open,
    required this.viewModel,
  });

  final LessonEntry entry;
  final String zoneId;
  final bool joinable;
  final bool open;
  final ScheduleViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final manage =
        sl<FeatureFlags>().lessonChangesV1 &&
        (joinable || entry.booking.status == BookingStatus.cancelled);
    if (!joinable && !manage) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(height: UsaydSize.hairline, color: context.tokens.line),
        Padding(
          padding: const EdgeInsets.all(UsaydSpace.s12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s6,
            children: [
              if (joinable)
                _JoinFooter(entry: entry, open: open, viewModel: viewModel),
              if (manage)
                UsaydButton(
                  label: context.l10n.lessonManageAction,
                  variant: UsaydButtonVariant.ghost,
                  size: UsaydButtonSize.sm,
                  expand: true,
                  onPressed: () => unawaited(
                    showLessonManage(
                      context,
                      entry: entry,
                      zoneId: zoneId,
                      onChanged: viewModel.load,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
