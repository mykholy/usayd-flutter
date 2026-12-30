import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_home_catalog.dart';
import 'package:usayd_flutter/features/today/domain/entities/today_entities.dart';
import 'package:usayd_flutter/features/today/domain/teacher_filter.dart';

final _now = DateTime.utc(2027, 1, 10);

List<String> _ids(TeacherFilter f, {Map<String, DateTime> next = const {}}) => [
  for (final t in sampleFeaturedTeachers)
    if (f.matches(t, nextSlotUtc: next[t.id], nowUtc: _now)) t.id,
];

void main() {
  test('no filter shows everyone', () {
    expect(_ids(const TeacherFilter()), hasLength(4));
  });

  test('specialty, gender and language combine', () {
    expect(
      _ids(
        const TeacherFilter(
          specialty: TeacherSpecialty.tajweed,
          gender: TeacherGender.female,
          language: 'en',
        ),
      ),
      ['teacher-4'],
    );
  });

  test('this week drops later and unknown times', () {
    expect(
      _ids(
        const TeacherFilter(thisWeek: true),
        next: {
          'teacher-1': _now.add(const Duration(days: 7)),
          'teacher-2': _now.add(const Duration(days: 8)),
        },
      ),
      ['teacher-1'],
    );
  });

  test('search ignores Arabic marks, alef forms and case', () {
    expect(_ids(const TeacherFilter(query: 'فَاطمه')), isEmpty);
    expect(_ids(const TeacherFilter(query: 'فَاطمة')), ['teacher-4']);
    expect(
      _ids(const TeacherFilter(query: 'احمد')),
      _ids(const TeacherFilter(query: 'أحمد')),
    );
    expect(_ids(const TeacherFilter(query: 'QIRA')), ['teacher-4']);
  });
}
