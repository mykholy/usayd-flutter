part of '../schedule_screen.dart';

/// “Manage lesson” under the join button (USYD-781, behind
/// `lessonChangesV1`). What the learner may change is the server's call, so
/// the link shows for every upcoming lesson. Kids have no Schedule route (a
/// child's cancel needs a guardian, undecided — O-04).
class _ManageLink extends StatelessWidget {
  const _ManageLink({
    required this.entry,
    required this.zoneId,
    required this.viewModel,
  });

  final LessonEntry entry;
  final String zoneId;
  final ScheduleViewModel viewModel;

  static bool shows(BuildContext context) => sl<FeatureFlags>().lessonChangesV1;

  @override
  Widget build(BuildContext context) => UsaydButton(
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
  );
}
