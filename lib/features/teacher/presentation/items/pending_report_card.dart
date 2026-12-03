part of '../teacher_today_screen.dart';

/// “Report: Learner A · Due within 24 h” + Write.
class _PendingReportCard extends StatelessWidget {
  const _PendingReportCard({required this.report});

  final PendingReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydCard(
      child: ListRow(
        leadingIcon: UsaydIcons.fileText,
        title: l10n.teacherReportFor(report.learnerLabel),
        subtitle: l10n.teacherReportDue,
        showDivider: false,
        trailing: UsaydButton(
          label: l10n.teacherWrite,
          size: UsaydButtonSize.sm,
          variant: UsaydButtonVariant.secondary,
          onPressed: () => context.go(AppRoute.teacherReport(report.lessonId)),
        ),
      ),
    );
  }
}
