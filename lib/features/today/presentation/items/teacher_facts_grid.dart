part of '../teacher_profile_screen.dart';

/// Facts (`.u-facts`): languages, riwayah, who they teach, lesson length —
/// two per row, equal heights, each with a zellige badge.
class _TeacherFactsGrid extends StatelessWidget {
  const _TeacherFactsGrid({required this.teacher});

  final FeaturedTeacher teacher;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final riwayah = teacher.riwayah;
    final minutes = teacher.lessonMinutes;
    final facts = [
      _Fact(
        icon: UsaydIcons.languages,
        tone: HomeTone.info,
        label: l10n.teacherFactLanguages,
        value: context.loc(teacher.languages),
      ),
      if (riwayah != null)
        _Fact(
          icon: UsaydIcons.bookMarked,
          tone: HomeTone.warn,
          label: l10n.teacherFactRiwayah,
          value: context.loc(riwayah),
        ),
      _Fact(
        icon: UsaydIcons.users,
        tone: HomeTone.ok,
        label: l10n.teacherFactTeaches,
        value: switch (teacher.audience) {
          TeacherAudience.children => l10n.teacherAudienceChildren,
          TeacherAudience.adults => l10n.teacherAudienceAdults,
          TeacherAudience.all => l10n.teacherAudienceAll,
        },
      ),
      if (minutes != null)
        _Fact(
          icon: UsaydIcons.clock,
          tone: HomeTone.clay,
          label: l10n.teacherFactLength,
          value: l10n.teacherMinutes(context.fmt.count(minutes)),
        ),
    ];
    return Column(
      spacing: UsaydSpace.s10,
      children: [
        for (var i = 0; i < facts.length; i += 2)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s10,
              children: [
                Expanded(child: facts[i]),
                Expanded(
                  child: i + 1 < facts.length
                      ? facts[i + 1]
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({
    required this.icon,
    required this.tone,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final HomeTone tone;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final (bg, fg) = tone.colors(c);
    return Semantics(
      container: true,
      label: '$label: $value',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(UsaydSpace.s14),
        decoration: BoxDecoration(
          color: c.bgRaised,
          borderRadius: BorderRadius.circular(context.mode.cardRadius),
          border: Border.all(color: c.line),
          boxShadow: c.sh1,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: UsaydSpace.s8,
          children: [
            ZelligeBadge(
              icon: icon,
              background: bg,
              foreground: fg,
              size: 38,
              radius: UsaydRadius.ico,
            ),
            Text(label, style: context.type.caption.copyWith(color: c.tx2)),
            Text(value, style: context.type.title),
          ],
        ),
      ),
    );
  }
}
