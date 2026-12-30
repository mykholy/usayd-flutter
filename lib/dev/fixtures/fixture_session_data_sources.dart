import '../../core/contracts/api_contract.dart';
import '../../core/contracts/learning_models.dart';
import '../../core/contracts/session_models.dart';
import '../../core/contracts/shared_views.dart';
import '../../features/classroom/data/datasources/classroom_remote_data_source.dart';
import '../../features/classroom/domain/entities/classroom_entities.dart';
import '../../features/competition/data/datasources/competition_remote_data_source.dart';
import '../../features/competition/domain/entities/competition_entities.dart';
import '../../features/exam/data/datasources/exam_remote_data_source.dart';
import '../../features/exam/domain/entities/exam_entities.dart';
import '../../features/teacher/data/datasources/teacher_remote_data_source.dart';
import '../../features/teacher/domain/entities/teacher_entities.dart';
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

/// SAMPLE teacher day in Cairo (UTC+02:00).
class FixtureTeacherDataSource implements TeacherRemoteDataSource {
  FixtureTeacherDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;
  final Map<String, ReportDraft> _drafts = {};

  TeacherLesson _lesson(
    String id,
    int hour,
    int minute,
    String label,
    String initial,
    LocalizedText program, {
    String? provider,
    bool minor = false,
  }) => TeacherLesson(
    entry: LessonEntry(
      booking: Booking(
        id: id,
        learnerId: 'l-$id',
        teacherId: 't',
        lessonId: 'lesson-$id',
        startAt: time.todayUtc(hour, minute),
        timezone: 'Africa/Cairo',
        status: BookingStatus.confirmed,
      ),
      program: program,
      providerName: provider,
    ),
    learnerLabel: label,
    initial: initial,
    minor: minor,
  );

  @override
  Future<TeacherDayView> getBookings() => scenario.run(
    () => TeacherDayView(
      zoneId: 'Africa/Cairo',
      lessons: [
        _lesson(
          'a',
          15,
          0,
          'Learner A',
          'A',
          const LocalizedText(ar: 'تجويد', en: 'Tajweed'),
          provider: 'LiveKit',
        ),
        _lesson(
          'b',
          15,
          30,
          'Learner B',
          'B',
          const LocalizedText(ar: 'حفظ', en: 'Memorization'),
          minor: true,
        ),
        _lesson(
          'c',
          16,
          30,
          'Learner C',
          'C',
          const LocalizedText(ar: 'تقييم', en: 'Assessment'),
          provider: 'Google Meet',
        ),
      ],
      pendingReports: const [
        PendingReport(lessonId: 'lesson-a', learnerLabel: 'Learner A'),
      ],
    ),
    empty: () => const TeacherDayView(zoneId: 'Africa/Cairo'),
  );

  @override
  Future<ReportDraft> loadReport(String lessonId) => scenario.run(
    () =>
        _drafts[lessonId] ??
        ReportDraft(
          lessonId: lessonId,
          learnerLabel: lessonId == 'lesson-b' ? 'Learner B' : 'Learner A',
          segments: const [
            ReportSegment(
              id: 'mulk-1-5',
              label: LocalizedText(ar: 'الملك ١–٥', en: 'Al-Mulk 1–5'),
            ),
          ],
        ),
  );

  @override
  Future<void> saveLocalDraft(ReportDraft draft) async =>
      _drafts[draft.lessonId] = draft;

  @override
  Future<ReportDraft> saveLessonReportDraft(ReportDraft draft) async => draft;

  @override
  Future<void> postLessonReport(
    String lessonId,
    LessonReportRequest request, {
    required String idempotencyKey,
  }) async => _drafts.remove(lessonId);
}
