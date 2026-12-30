import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../shared/widgets/choice_pill.dart';
import '../../domain/entities/today_entities.dart';
import '../../domain/teacher_filter.dart';

/// Search field and filter pills above the teachers list (USYD-761). Tapping
/// a chosen pill clears it.
class TeacherFilters extends StatelessWidget {
  const TeacherFilters({
    super.key,
    required this.search,
    required this.filter,
    required this.onChanged,
  });

  final TextEditingController search;
  final TeacherFilter filter;
  final ValueChanged<TeacherFilter> onChanged;

  TeacherFilter _with({
    String? query,
    TeacherSpecialty? Function()? specialty,
    TeacherGender? Function()? gender,
    String? Function()? language,
    bool? thisWeek,
  }) => TeacherFilter(
    query: query ?? filter.query,
    specialty: specialty == null ? filter.specialty : specialty(),
    gender: gender == null ? filter.gender : gender(),
    language: language == null ? filter.language : language(),
    thisWeek: thisWeek ?? filter.thisWeek,
  );

  Widget _pill(
    String id,
    String label,
    bool selected,
    TeacherFilter Function() next,
  ) => ChoicePill(
    key: ValueKey('filter-$id'),
    label: label,
    selected: selected,
    onTap: () => onChanged(next()),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s10,
      children: [
        UsaydTextField(
          label: l10n.teachersSearch,
          controller: search,
          onChanged: (q) => onChanged(_with(query: q)),
        ),
        Wrap(
          spacing: UsaydSpace.s8,
          runSpacing: UsaydSpace.s8,
          children: [
            for (final (s, label) in [
              (TeacherSpecialty.tajweed, l10n.teachersTajweed),
              (TeacherSpecialty.hifz, l10n.teachersHifz),
              (TeacherSpecialty.ijazah, l10n.teachersIjazah),
            ])
              _pill(
                s.name,
                label,
                filter.specialty == s,
                () => _with(specialty: () => filter.specialty == s ? null : s),
              ),
            for (final (g, label) in [
              (TeacherGender.female, l10n.teachersFemale),
              (TeacherGender.male, l10n.teachersMale),
            ])
              _pill(
                g.name,
                label,
                filter.gender == g,
                () => _with(gender: () => filter.gender == g ? null : g),
              ),
            for (final (code, label) in [
              ('ar', l10n.teachersArabic),
              ('en', l10n.teachersEnglish),
            ])
              _pill(
                code,
                label,
                filter.language == code,
                () => _with(
                  language: () => filter.language == code ? null : code,
                ),
              ),
            _pill(
              'week',
              l10n.teachersThisWeek,
              filter.thisWeek,
              () => _with(thisWeek: !filter.thisWeek),
            ),
          ],
        ),
      ],
    );
  }
}
