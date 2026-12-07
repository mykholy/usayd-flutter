part of '../chat_thread_screen.dart';

/// The teacher's grade on a recitation, then the tajweed points as chips.
class _GradeBlock extends StatelessWidget {
  const _GradeBlock({required this.grade, required this.mine});

  final RecitationGrade grade;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final fg = mine ? c.txOnBrand : c.tx;
    final quiet = mine ? c.txOnBrand2 : c.tx3;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: mine ? c.txOnBrand.withValues(alpha: 0.08) : c.bgSunken,
        borderRadius: BorderRadius.circular(UsaydRadius.md),
      ),
      child: Padding(
        padding: const EdgeInsets.all(UsaydSpace.s10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: UsaydSpace.s8,
          children: [
            Row(
              spacing: UsaydSpace.s6,
              children: [
                UsaydIcon(
                  UsaydIcons.award,
                  size: UsaydSize.iconS,
                  color: c.lamp,
                ),
                Expanded(
                  child: Text(
                    context.l10n.chatGrade,
                    style: t.caption.copyWith(color: quiet),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.lamp,
                    borderRadius: BorderRadius.circular(UsaydRadius.full),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: UsaydSpace.s10,
                      vertical: UsaydSpace.s2,
                    ),
                    child: Text(
                      grade.label,
                      style: t.labelS.copyWith(
                        color: c.onLamp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            if (grade.notes.isNotEmpty)
              Wrap(
                spacing: UsaydSpace.s6,
                runSpacing: UsaydSpace.s6,
                children: [
                  for (final note in grade.notes)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(UsaydRadius.full),
                        border: Border.all(color: quiet.withValues(alpha: 0.5)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: UsaydSpace.s8,
                          vertical: UsaydSpace.s2,
                        ),
                        child: Text(note, style: t.labelS.copyWith(color: fg)),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
