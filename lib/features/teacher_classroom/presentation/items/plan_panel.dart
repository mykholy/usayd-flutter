part of '../teacher_classroom_screen.dart';

/// Today's range with the ones before and after, and the mistake marks. The
/// reader is a placeholder, never Quran text (O-06).
class _PlanPanel extends StatelessWidget {
  const _PlanPanel({
    required this.session,
    required this.index,
    required this.ayah,
    required this.marks,
    required this.onRange,
    required this.onAyah,
    required this.onMark,
    required this.onRemove,
  });

  final TeacherSession session;
  final int index;
  final int? ayah;
  final List<MistakeMark> marks;
  final ValueChanged<int> onRange;
  final ValueChanged<int> onAyah;
  final ValueChanged<MistakeKind> onMark;
  final ValueChanged<MistakeMark> onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final range = session.ranges[index];
    return UsaydCard(
      title: l10n.tcPlan,
      icon: UsaydIcons.bookOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: UsaydSpace.s8,
            runSpacing: UsaydSpace.s8,
            children: [
              UsaydButton(
                label: l10n.tcPrevious,
                size: UsaydButtonSize.sm,
                variant: UsaydButtonVariant.secondary,
                onPressed: index > 0 ? () => onRange(index - 1) : null,
              ),
              UsaydButton(
                label: l10n.tcNext,
                size: UsaydButtonSize.sm,
                variant: UsaydButtonVariant.secondary,
                onPressed: index < session.ranges.length - 1
                    ? () => onRange(index + 1)
                    : null,
              ),
            ],
          ),
          if (index == session.current)
            Text(l10n.tcToday, style: context.type.label),
          QuranReaderPlaceholder(
            surahName: context.loc(range.surah),
            ayahNumbers: range.ayahs,
            highlighted: ayah,
          ),
          Text(l10n.tcChooseAyah, style: context.type.label),
          Wrap(
            spacing: UsaydSpace.s8,
            runSpacing: UsaydSpace.s8,
            children: [
              for (final a in range.ayahs)
                UsaydButton(
                  key: ValueKey('ayah-$a'),
                  label: context.fmt.digits('$a'),
                  semanticLabel: l10n.tcAyah(context.fmt.digits('$a')),
                  size: UsaydButtonSize.sm,
                  variant: a == ayah
                      ? UsaydButtonVariant.accent
                      : UsaydButtonVariant.secondary,
                  onPressed: () => onAyah(a),
                ),
            ],
          ),
          for (final kind in MistakeKind.values)
            UsaydButton(
              key: ValueKey('mark-${kind.name}'),
              label: l10n.tcMistake(kind.name),
              expand: true,
              variant: UsaydButtonVariant.secondary,
              onPressed: ayah == null ? null : () => onMark(kind),
            ),
          Text(l10n.tcMarks, style: context.type.label),
          if (marks.isEmpty) Text(l10n.tcNoMarks, style: context.type.caption),
          for (final m in marks)
            ListRow(
              title: l10n.tcMistake(m.kind.name),
              subtitle: l10n.tcPlace(
                context.loc(m.range.surah),
                context.fmt.digits('${m.ayah}'),
              ),
              trailing: UsaydButton(
                label: l10n.tcRemove,
                size: UsaydButtonSize.sm,
                variant: UsaydButtonVariant.secondary,
                onPressed: () => onRemove(m),
              ),
            ),
        ],
      ),
    );
  }
}
