part of '../assessment_screen.dart';

class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    child: Text(
      text,
      style: context.type.h3.copyWith(fontWeight: FontWeight.w800),
    ),
  );
}

/// A question and its pills.
class _Question extends StatelessWidget {
  const _Question(this.title, this.choices);

  final String title;
  final List<(String, String, bool, VoidCallback)> choices;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: UsaydSpace.s8,
    children: [
      _Heading(title),
      Wrap(
        spacing: UsaydSpace.s8,
        runSpacing: UsaydSpace.s8,
        children: [
          for (final (id, label, selected, onTap) in choices)
            ChoicePill(
              key: ValueKey('assess-$id'),
              label: label,
              selected: selected,
              onTap: onTap,
            ),
        ],
      ),
    ],
  );
}

/// Step 1: a few short questions.
class _About extends StatelessWidget {
  const _About(this.viewModel, this.form, this.state);

  final AssessmentViewModel viewModel;
  final AssessmentForm form;
  final AssessmentState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final a = state.answers;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        const SampleDataTag(),
        Text(l10n.assessNoPay),
        _Question(l10n.assessGoal, [
          for (final g in AssessmentGoal.values)
            (
              'goal-${g.name}',
              switch (g) {
                AssessmentGoal.hifz => l10n.assessGoalHifz,
                AssessmentGoal.tajweed => l10n.assessGoalTajweed,
                AssessmentGoal.ijazah => l10n.assessGoalIjazah,
                AssessmentGoal.recitation => l10n.assessGoalRecitation,
              },
              a.goal == g,
              () => viewModel.answer(a.copyWith(goal: g)),
            ),
        ]),
        _Question(l10n.assessLevel, [
          for (final c in form.levels)
            (
              'level-${c.id}',
              context.loc(c.label),
              a.levelId == c.id,
              () => viewModel.answer(a.copyWith(levelId: c.id)),
            ),
        ]),
        _Question(l10n.assessLanguage, [
          for (final c in form.languages)
            (
              'language-${c.id}',
              context.loc(c.label),
              a.languageId == c.id,
              () => viewModel.answer(a.copyWith(languageId: c.id)),
            ),
        ]),
        if (viewModel.teacherId == null)
          _Question(l10n.assessTeacher, [
            for (final t in TeacherPreference.values)
              (
                'teacher-${t.name}',
                switch (t) {
                  TeacherPreference.any => l10n.assessTeacherAny,
                  TeacherPreference.female => l10n.assessTeacherFemale,
                  TeacherPreference.male => l10n.assessTeacherMale,
                },
                a.teacher == t,
                () => viewModel.answer(a.copyWith(teacher: t)),
              ),
          ]),
        UsaydButton(
          key: const ValueKey('assess-show-times'),
          label: l10n.assessShowTimes,
          size: UsaydButtonSize.lg,
          expand: true,
          onPressed: a.complete ? () => unawaited(viewModel.showTimes()) : null,
        ),
      ],
    );
  }
}
