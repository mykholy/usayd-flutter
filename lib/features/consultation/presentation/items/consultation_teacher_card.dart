part of '../consultation_teachers_screen.dart';

/// A teacher who accepts consultations: portrait, name, field, verified chip,
/// the cheapest length, the next free time and “Choose”.
class _ConsultationTeacherCard extends StatelessWidget {
  const _ConsultationTeacherCard({
    required this.teacher,
    required this.zoneId,
    required this.onChoose,
  });

  final ConsultationTeacher teacher;
  final String zoneId;
  final VoidCallback onChoose;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final fmt = context.fmt;
    final cheapest = teacher.cheapest;
    final next = teacher.nextFreeAt;
    return UsaydCard(
      padding: const EdgeInsets.all(UsaydSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          Row(
            spacing: UsaydSpace.s12,
            children: [
              TeacherPortrait(
                name: teacher.name,
                seed: teacher.id,
                width: 64,
                height: 64,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: UsaydSpace.s4,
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
                    Text(
                      context.loc(teacher.specialties),
                      style: context.type.bodyS.copyWith(color: c.tx2),
                    ),
                    if (teacher.verified)
                      StatusChip(
                        label: l10n.homeTeacherVerified,
                        tone: ChipTone.ok,
                        icon: UsaydIcons.badgeCheck,
                      ),
                  ],
                ),
              ),
            ],
          ),
          Wrap(
            spacing: UsaydSpace.s16,
            runSpacing: UsaydSpace.s6,
            children: [
              if (cheapest != null)
                _Fact(
                  icon: UsaydIcons.wallet,
                  text: l10n.consultationFrom(
                    consultationMoney(context, cheapest.price),
                  ),
                ),
              _Fact(
                icon: UsaydIcons.calendarDays,
                text: next == null
                    ? l10n.consultationNoSlot
                    : l10n.consultationNextFree(
                        '${fmt.shortDate(next, zoneId)} · '
                        '${fmt.time(next, zoneId)}',
                      ),
              ),
            ],
          ),
          UsaydButton(
            label: l10n.consultationChoose,
            trailingIcon: UsaydIcons.arrowRight,
            expand: true,
            onPressed: next == null ? null : onChoose,
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: UsaydSpace.s6,
    children: [
      ExcludeSemantics(
        child: Icon(
          icon,
          size: UsaydSize.iconS,
          color: context.tokens.txAccent,
        ),
      ),
      Flexible(
        child: Text(
          text,
          style: context.type.label.copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    ],
  );
}
