import 'entities/today_entities.dart';

/// Search and filters of the teachers list (USYD-761). Unset means any.
class TeacherFilter {
  const TeacherFilter({
    this.query = '',
    this.specialty,
    this.gender,
    this.language,
    this.thisWeek = false,
  });

  final String query;
  final TeacherSpecialty? specialty;
  final TeacherGender? gender;

  /// A language code (`ar`, `en`).
  final String? language;

  /// Only teachers with a free time in the next seven days.
  final bool thisWeek;

  bool matches(
    FeaturedTeacher teacher, {
    required DateTime? nextSlotUtc,
    required DateTime nowUtc,
  }) {
    if (specialty != null && !teacher.specialtyKeys.contains(specialty)) {
      return false;
    }
    if (gender != null && teacher.gender != gender) return false;
    if (language != null && !teacher.languageCodes.contains(language)) {
      return false;
    }
    if (thisWeek &&
        (nextSlotUtc == null ||
            nextSlotUtc.isAfter(nowUtc.add(const Duration(days: 7))))) {
      return false;
    }
    final q = _fold(query);
    return q.isEmpty ||
        _fold(
          '${teacher.name} ${teacher.specialties.ar} ${teacher.specialties.en}',
        ).contains(q);
  }

  /// Ignores case, Arabic marks and the written forms of alef.
  static String _fold(String text) => text
      .trim()
      .toLowerCase()
      .replaceAll(RegExp('[\u064B-\u065F\u0670]'), '')
      .replaceAll(RegExp('[أإآ]'), 'ا');
}
