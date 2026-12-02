part of '../today_screen.dart';

/// Featured teachers (UX-MOBILE-016 on Today): supervision-chosen, no
/// ratings or learner counts.
class _TeachersSection extends StatelessWidget {
  const _TeachersSection({required this.teachers});

  final List<FeaturedTeacher> teachers;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return HomeSection(
      title: l10n.homeTeachersTitle,
      note: l10n.homeTeachersNote,
      actionLabel: l10n.homeTeachersAll,
      onAction: () => context.push(AppRoute.web(WebDestination.teachers)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s10,
        children: [
          _HomeRail(
            label: l10n.homeTeachersTitle,
            itemWidth: 196,
            children: [
              for (final t in teachers)
                FeaturedTeacherCard(
                  teacher: t,
                  onViewProfile: () =>
                      context.push(AppRoute.teacherProfile(t.id), extra: t),
                ),
            ],
          ),
          Text(
            l10n.homeTeachersNoRatings,
            style: context.type.caption.copyWith(color: context.tokens.tx2),
          ),
        ],
      ),
    );
  }
}
