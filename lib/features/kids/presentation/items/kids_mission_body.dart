part of '../kids_mission_screen.dart';

/// Framed mission, lesson card, lantern week and the teacher's note beside
/// an arch portrait. Kids mode shows no prices, payments, teacher browsing,
/// chat or ranking — a guardian subscribes outside it.
class _KidsMissionBody extends StatelessWidget {
  const _KidsMissionBody({required this.view});

  final KidsMissionView view;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final days = [
      l10n.kidsDaySa,
      l10n.kidsDaySu,
      l10n.kidsDayMo,
      l10n.kidsDayTu,
      l10n.kidsDayWe,
      l10n.kidsDayTh,
      l10n.kidsDayFr,
    ];
    final lit = view.week.where((d) => d).length;
    final lessonAt = view.lessonAt;
    final note = view.teacherNote;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s20,
      children: [
        const SampleDataTag(),
        RiseIn(
          child: OrnateFrame(
            color: UsaydPalette.kidsGold,
            child: MissionCard(
              eyebrow: l10n.kidsTodayMission,
              title: context.loc(view.mission),
              stepsText: l10n.kidsMissionSteps,
              actionLabel: l10n.kidsStartMission,
              onStart: () => context.go(AppRoute.kidsPath),
            ),
          ),
        ),
        if (lessonAt != null)
          RiseIn(
            index: 1,
            child: UsaydCard(
              child: Row(
                spacing: UsaydSpace.s12,
                children: [
                  ZelligeBadge(
                    icon: UsaydIcons.video,
                    background: context.tokens.infoBg,
                    foreground: context.tokens.info,
                    size: 52,
                    radius: UsaydRadius.lg,
                  ),
                  Expanded(
                    child: ListRow(
                      title: l10n.kidsLessonAt(fmt.time(lessonAt, view.zoneId)),
                      subtitle: l10n.kidsLessonCard,
                      showDivider: false,
                      trailing: UsaydButton(
                        label: l10n.kidsJoin,
                        variant: UsaydButtonVariant.secondary,
                        onPressed: () =>
                            context.push(AppRoute.classroom('lesson-kids')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        RiseIn(
          index: 2,
          child: UsaydCard(
            title: l10n.kidsWeekTitle,
            child: LanternWeek(
              days: [
                for (var i = 0; i < 7; i++)
                  LanternDay(
                    label: days[i],
                    lit: i < view.week.length && view.week[i],
                  ),
              ],
              caption: l10n.kidsWeekLit(lit, fmt.count(lit)),
            ),
          ),
        ),
        if (note != null)
          RiseIn(
            index: 3,
            child: UsaydCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: UsaydSpace.s12,
                children: [
                  ArchFrame(
                    width: 60,
                    height: 76,
                    frameColor: UsaydPalette.kidsMint,
                    child: Padding(
                      padding: const EdgeInsets.only(top: UsaydSpace.s12),
                      child: Icon(
                        UsaydIcons.bookOpen,
                        size: UsaydSize.iconL,
                        color: context.tokens.txAccent,
                      ),
                    ),
                  ),
                  Expanded(
                    child: TeacherNoteBubble(
                      eyebrow: l10n.kidsNoteTitle,
                      note: context.loc(note),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
