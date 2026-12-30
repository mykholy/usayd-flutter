part of '../home_showcase.dart';

/// Card for a featured teacher (UX-MOBILE-016 `.u-tmini`): a pastel band
/// with a doodle wallpaper, the portrait overlapping its edge, the verified
/// and ijazah chips, then name, specialties, audience, a short bio and “View
/// profile”. No ratings or learner counts by design.
class FeaturedTeacherCard extends StatelessWidget {
  const FeaturedTeacherCard({
    super.key,
    required this.teacher,
    required this.onViewProfile,
    this.onBook,
    this.nextSlot,
  });

  final FeaturedTeacher teacher;
  final VoidCallback onViewProfile;

  /// Book and the next free time, when booking is on (USYD-761).
  final VoidCallback? onBook;
  final String? nextSlot;

  static const double _band = 84;
  static const double _portrait = 84;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final tones = [c.warnBg, c.okBg, c.infoBg, c.clayBg];
    final tone =
        tones[teacher.id.codeUnits.fold(0, (a, b) => a + b) % tones.length];
    final radius = BorderRadius.circular(UsaydRadius.lg);
    final bio = teacher.bio;
    return Container(
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: radius,
        border: Border.all(color: c.line),
        boxShadow: c.sh1,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: _band + _portrait / 2,
              child: Stack(
                children: [
                  Positioned.fill(
                    bottom: _portrait / 2,
                    child: ColoredBox(
                      color: tone,
                      child: CustomPaint(
                        painter: DoodlePatternPainter(
                          color: c.tx.withValues(alpha: 0.07),
                          textDirection: Directionality.of(context),
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: UsaydSpace.s16,
                    bottom: 0,
                    child: TeacherPortrait(
                      name: teacher.name,
                      seed: teacher.id,
                      photoUrl: teacher.photoUrl,
                      frameColor: c.bgRaised,
                      width: _portrait,
                      height: _portrait,
                    ),
                  ),
                  PositionedDirectional(
                    end: UsaydSpace.s12,
                    top: UsaydSpace.s12,
                    child: _TeacherChips(teacher: teacher),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                UsaydSpace.s16,
                UsaydSpace.s4,
                UsaydSpace.s16,
                UsaydSpace.s16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s10,
                children: [
                  ContentSlot.data(
                    slotKey: 'teacher.name',
                    child: Text(
                      teacher.name,
                      style: context.type.h3.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  _TeacherFact(
                    icon: UsaydIcons.bookOpen,
                    text: context.loc(teacher.specialties),
                    tone: c.okBg,
                  ),
                  _TeacherFact(
                    icon: UsaydIcons.users,
                    text: teacherAudienceLabel(l10n, teacher.audience),
                    tone: c.infoBg,
                  ),
                  if (bio != null)
                    Text(
                      context.loc(bio),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: context.type.bodyS.copyWith(color: c.tx2),
                    ),
                  if (nextSlot != null)
                    _TeacherFact(
                      icon: UsaydIcons.calendarPlus,
                      text: nextSlot!,
                      tone: c.warnBg,
                    ),
                  if (onBook != null)
                    UsaydButton(
                      key: ValueKey('book-${teacher.id}'),
                      label: l10n.bookTitle,
                      variant: UsaydButtonVariant.accent,
                      expand: true,
                      onPressed: onBook,
                    ),
                  UsaydButton(
                    label: l10n.homeTeacherViewProfile,
                    trailingIcon: UsaydIcons.arrowRight,
                    expand: true,
                    onPressed: onViewProfile,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One line of teacher detail: a small pastel icon disc and the text.
class _TeacherFact extends StatelessWidget {
  const _TeacherFact({
    required this.icon,
    required this.text,
    required this.tone,
  });

  final IconData icon;
  final String text;
  final Color tone;

  @override
  Widget build(BuildContext context) => Row(
    spacing: UsaydSpace.s10,
    children: [
      ExcludeSemantics(
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          child: Icon(icon, size: UsaydSize.iconS, color: context.tokens.tx),
        ),
      ),
      Expanded(
        child: Text(
          text,
          style: context.type.label.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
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
