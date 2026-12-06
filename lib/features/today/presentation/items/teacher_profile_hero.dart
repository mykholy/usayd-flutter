part of '../teacher_profile_screen.dart';

/// Night hero over Al-Azhar: large arch portrait, the name in Amiri, the
/// headline, an ornament rule and the trust badges.
class _TeacherProfileHero extends StatelessWidget {
  const _TeacherProfileHero({required this.teacher});

  final FeaturedTeacher teacher;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final headline = teacher.headline;
    return Column(
      spacing: UsaydSpace.s10,
      children: [
        TeacherPortrait(
          name: teacher.name,
          seed: teacher.id,
          photoUrl: teacher.photoUrl,
          frameColor: c.lamp,
          width: 116,
          height: 142,
        ),
        Semantics(
          header: true,
          child: ContentSlot.data(
            slotKey: 'teacher.name',
            child: Text(
              teacher.name,
              textAlign: TextAlign.center,
              style: context.type.h1.copyWith(color: context.surfaceTx),
            ),
          ),
        ),
        if (headline != null)
          Text(
            context.loc(headline),
            textAlign: TextAlign.center,
            style: context.type.bodyS.copyWith(color: context.surfaceTx2),
          ),
        const _OrnamentRule(),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: UsaydSpace.s6,
          runSpacing: UsaydSpace.s6,
          children: [
            if (teacher.verified)
              StatusChip(
                label: l10n.homeTeacherVerified,
                icon: UsaydIcons.badgeCheck,
                onNight: context.onNight,
              ),
            if (teacher.safeguardingDone)
              StatusChip(
                label: l10n.teacherSafeguardingBadge,
                icon: UsaydIcons.shieldCheck,
                onNight: context.onNight,
              ),
            if (teacher.ijazahTrack)
              StatusChip(
                label: l10n.homeTeacherIjazah,
                icon: UsaydIcons.graduationCap,
                onNight: context.onNight,
              ),
          ],
        ),
      ],
    );
  }
}

/// Hairline — eight-point star — hairline, in lamp gold.
class _OrnamentRule extends StatelessWidget {
  const _OrnamentRule();

  @override
  Widget build(BuildContext context) {
    final lamp = context.tokens.lamp;
    Widget line() => Container(
      width: 56,
      height: UsaydSize.hairline,
      color: lamp.withValues(alpha: 0.5),
    );
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: UsaydSpace.s8,
        children: [
          line(),
          OrnamentStar(size: 10, color: lamp),
          line(),
        ],
      ),
    );
  }
}
