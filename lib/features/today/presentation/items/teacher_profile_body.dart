part of '../teacher_profile_screen.dart';

/// Facts → about (quoted) → credentials → specialties → approach.
class _TeacherProfileBody extends StatelessWidget {
  const _TeacherProfileBody({required this.teacher});

  final FeaturedTeacher teacher;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final bio = teacher.bio;
    final approach = teacher.approach;
    final reading = context.type.body.copyWith(height: 1.7);
    var i = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        const SampleDataTag(),
        RiseIn(
          index: i++,
          child: _TeacherFactsGrid(teacher: teacher),
        ),
        if (bio != null)
          RiseIn(
            index: i++,
            child: UsaydCard(
              title: l10n.teacherAbout,
              icon: UsaydIcons.quote,
              child: Text(context.loc(bio), style: reading),
            ),
          ),
        RiseIn(
          index: i++,
          child: _TeacherCredentialsCard(teacher: teacher),
        ),
        if (teacher.specialtyTags.isNotEmpty)
          RiseIn(
            index: i++,
            child: UsaydCard(
              title: l10n.teacherSpecialties,
              icon: UsaydIcons.sparkles,
              child: Wrap(
                spacing: UsaydSpace.s8,
                runSpacing: UsaydSpace.s8,
                children: [
                  for (final tag in teacher.specialtyTags)
                    StatusChip(label: context.loc(tag), tone: ChipTone.brand),
                ],
              ),
            ),
          ),
        if (approach != null)
          RiseIn(
            index: i++,
            child: UsaydCard(
              title: l10n.teacherApproach,
              icon: UsaydIcons.lightbulb,
              child: Text(context.loc(approach), style: reading),
            ),
          ),
        Text(
          l10n.homeTeachersNoRatings,
          textAlign: TextAlign.center,
          style: context.type.caption.copyWith(color: c.tx2),
        ),
      ],
    );
  }
}
