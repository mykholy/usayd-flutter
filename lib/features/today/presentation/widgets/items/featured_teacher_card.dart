part of '../home_showcase.dart';

/// Rail card for a featured teacher (UX-MOBILE-016 `.u-tmini`): arch
/// portrait, name, specialties, verified chip, audience and “View profile”.
/// No ratings or learner counts by design.
class FeaturedTeacherCard extends StatelessWidget {
  const FeaturedTeacherCard({
    super.key,
    required this.teacher,
    required this.onViewProfile,
  });

  final FeaturedTeacher teacher;
  final VoidCallback onViewProfile;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    return UsaydCard(
      padding: const EdgeInsets.all(UsaydSpace.s16),
      fill: true,
      child: Column(
        spacing: UsaydSpace.s8,
        children: [
          TeacherPortrait(
            name: teacher.name,
            seed: teacher.id,
            photoUrl: teacher.photoUrl,
          ),
          ContentSlot.data(
            slotKey: 'teacher.name',
            child: Text(
              teacher.name,
              textAlign: TextAlign.center,
              style: context.type.title,
            ),
          ),
          Text(
            context.loc(teacher.specialties),
            textAlign: TextAlign.center,
            style: context.type.caption.copyWith(color: c.tx2),
          ),
          _TeacherChips(teacher: teacher),
          if (teacher.bio case final bio?)
            Text(
              context.loc(bio),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.type.bodyS.copyWith(color: c.tx),
            ),
          Text(
            teacherAudienceLabel(l10n, teacher.audience),
            textAlign: TextAlign.center,
            style: context.type.caption.copyWith(color: c.tx2),
          ),
          const Spacer(),
          UsaydButton(
            label: l10n.homeTeacherViewProfile,
            variant: UsaydButtonVariant.secondary,
            expand: true,
            onPressed: onViewProfile,
          ),
        ],
      ),
    );
  }
}

/// “Teaches: …” for [audience].
String teacherAudienceLabel(AppLocalizations l10n, TeacherAudience audience) =>
    switch (audience) {
      TeacherAudience.children => l10n.homeTeacherTeachesChildren,
      TeacherAudience.adults => l10n.homeTeacherTeachesAdults,
      TeacherAudience.all => l10n.homeTeacherTeachesAll,
    };

/// Verified + ijazah chips; each label states the status (never colour only).
class _TeacherChips extends StatelessWidget {
  const _TeacherChips({required this.teacher});

  final FeaturedTeacher teacher;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: UsaydSpace.s6,
      runSpacing: UsaydSpace.s6,
      children: [
        if (teacher.verified)
          StatusChip(
            label: l10n.homeTeacherVerified,
            tone: ChipTone.ok,
            icon: UsaydIcons.badgeCheck,
          ),
        if (teacher.ijazahTrack)
          StatusChip(
            label: l10n.homeTeacherIjazah,
            tone: ChipTone.warn,
            icon: UsaydIcons.graduationCap,
          ),
      ],
    );
  }
}
