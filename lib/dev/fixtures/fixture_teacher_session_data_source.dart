import '../../core/contracts/api_contract.dart';
import '../../features/teacher_classroom/data/datasources/teacher_session_remote_data_source.dart';
import '../../features/teacher_classroom/domain/entities/teacher_session.dart';
import 'fixture_scenario.dart';

/// SAMPLE live lesson for the teacher (dev flavor only). Ranges are
/// references, never Quran text (O-06).
class FixtureTeacherSessionDataSource
    implements TeacherSessionRemoteDataSource {
  FixtureTeacherSessionDataSource(this.scenario);

  final FixtureScenario scenario;

  static const _mulk = LocalizedText(ar: 'سورة الملك', en: 'Surah Al-Mulk');

  @override
  Future<TeacherSession> getSession(String lessonId) => scenario.run(
    () => TeacherSession(
      lessonId: lessonId,
      learnerLabel: lessonId == 'lesson-b' ? 'Learner B' : 'Learner A',
      minor: lessonId == 'lesson-b',
      providerLabel: 'LiveKit',
      current: 1,
      ranges: const [
        PlanRange(
          surah: LocalizedText(ar: 'سورة التحريم', en: 'Surah At-Tahrim'),
          fromAyah: 8,
          toAyah: 12,
        ),
        // Matches the sample report segment.
        PlanRange(surah: _mulk, fromAyah: 1, toAyah: 5, segmentId: 'mulk-1-5'),
        PlanRange(surah: _mulk, fromAyah: 6, toAyah: 11),
      ],
    ),
  );
}
