import '../../core/contracts/api_contract.dart';
import '../../core/contracts/session_models.dart';
import '../../features/classroom/data/datasources/classroom_remote_data_source.dart';
import '../../features/classroom/domain/entities/classroom_entities.dart';
import '../../features/competition/data/datasources/competition_remote_data_source.dart';
import '../../features/competition/domain/entities/competition_entities.dart';
import '../../features/exam/data/datasources/exam_remote_data_source.dart';
import '../../features/exam/domain/entities/exam_entities.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

const _baqarah = LocalizedText(ar: 'سورة البقرة', en: 'Surah Al-Baqarah');

/// SAMPLE classroom join (no provider SDK; capabilities unverified).
class FixtureClassroomDataSource implements ClassroomRemoteDataSource {
  const FixtureClassroomDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  @override
  Future<ClassroomSession> postLessonJoin(
    String lessonId, {
    required String idempotencyKey,
  }) => scenario.run(
    () => ClassroomSession(
      join: JoinResponse(
        provider: ClassroomProviderId.livekit,
        mode: JoinMode.embedded,
        expiresAt: time.todayUtc(17),
        capabilities: const {},
      ),
      readerSurah: _baqarah,
      readerAyahs: const [1, 2],
    ),
    errorCode: 'PROVIDER_UNAVAILABLE',
  );
}

/// SAMPLE exam attempt (question copy from the design).
class FixtureExamDataSource implements ExamRemoteDataSource {
  FixtureExamDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;
  int _version = 4;

  ExamAttempt _attempt() => ExamAttempt(
    id: 'attempt-sample',
    examId: 'exam-sample',
    learnerId: 'learner-sample',
    state: ExamAttemptState.active,
    deadlineAt: time.clock.nowUtc().add(
      const Duration(minutes: 11, seconds: 2),
    ),
    version: _version,
  );

  @override
  Future<ExamView> loadAttempt(String attemptId) => scenario.run(
    () => ExamView(
      attempt: _attempt(),
      questionId: 'q-5',
      questionNumber: 5,
      prompt: const LocalizedText(
        ar: 'ما حكم الميم الساكنة هنا؟',
        en: 'What rule applies to this sakin meem?',
      ),
      surah: _baqarah,
      ayahs: const [1],
      options: const [
        ExamOption(
          id: 'o1',
          label: LocalizedText(ar: 'إخفاء شفوي', en: 'Labial ikhfa'),
        ),
        ExamOption(
          id: 'o2',
          label: LocalizedText(ar: 'إظهار شفوي', en: 'Labial izhar'),
        ),
      ],
    ),
    errorCode: 'ATTEMPT_VERSION_CONFLICT',
  );

  @override
  Future<ExamAttempt> postExamCheckpoint(
    String attemptId, {
    required int attemptVersion,
    required List<ExamAnswer> answers,
    required String idempotencyKey,
  }) async {
    _version = attemptVersion + 1;
    return _attempt();
  }

  @override
  Future<ExamAttempt> submit(
    String attemptId, {
    required List<ExamAnswer> answers,
    required String idempotencyKey,
  }) async => _attempt();
}

/// SAMPLE challenges; score 92 is illustrative.
class FixtureCompetitionDataSource implements CompetitionRemoteDataSource {
  const FixtureCompetitionDataSource(this.scenario);

  final FixtureScenario scenario;

  @override
  Future<CompetitionView> getCompetitions() => scenario.run(
    () => const CompetitionView(
      cards: [
        CompetitionCard(
          competition: Competition(
            id: 'c-29',
            titleAr: 'مسابقة حفظ الجزء ٢٩',
            state: 'open',
            privacyMode: CompetitionPrivacy.private,
          ),
          title: LocalizedText(ar: 'مسابقة حفظ الجزء ٢٩', en: 'Juz 29 contest'),
          schedule: LocalizedText(
            ar: 'الجولة ١ تبدأ ٢٢ ديسمبر ٩:٠٠ م',
            en: 'Round 1 starts 22 Dec 9:00 PM',
          ),
          matchesLevel: true,
        ),
      ],
      result: CompetitionResult(score: 92, provisional: true),
    ),
    empty: () => const CompetitionView(),
  );
}
