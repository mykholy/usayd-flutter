import '../../core/contracts/api_contract.dart';
import '../../core/contracts/learning_models.dart';
import '../../core/contracts/session_models.dart';
import '../../core/contracts/shared_views.dart';
import '../../features/ai_coach/data/datasources/coach_remote_data_source.dart';
import '../../features/ai_coach/domain/entities/coach_entities.dart';
import '../../features/memory_map/data/datasources/memory_map_remote_data_source.dart';
import '../../features/memory_map/domain/entities/memory_map_entities.dart';
import '../../features/schedule/data/datasources/schedule_remote_data_source.dart';
import '../../features/schedule/domain/entities/schedule_entities.dart';
import '../../features/today/data/datasources/today_remote_data_source.dart';
import '../../features/today/domain/entities/today_entities.dart';
import 'fixture_home_catalog.dart';
import 'fixture_lesson_change_state.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

const _mulk = LocalizedText(ar: 'الملك', en: 'Al-Mulk');
const _tajweed = LocalizedText(ar: 'تجويد', en: 'Tajweed');
const _memorization = LocalizedText(ar: 'حفظ', en: 'Memorization');

Booking _booking(
  String id,
  DateTime start, {
  BookingStatus status = BookingStatus.confirmed,
}) => Booking(
  id: id,
  learnerId: 'learner-sample',
  teacherId: 'teacher-sample',
  lessonId: 'lesson-$id',
  startAt: start,
  endAt: start.add(const Duration(minutes: 45)),
  timezone: 'Asia/Riyadh',
  status: status,
);

/// Sample recommendation (UX-MOBILE-002/006 copy).
RecommendationView sampleSuggestion({
  RecommendationState state = RecommendationState.pendingTeacherReview,
  LocalizedText title = const LocalizedText(
    ar: 'راجع آخر صفحتين قبل الحصة',
    en: 'Review the last two pages before class',
  ),
  LocalizedText body = const LocalizedText(
    ar: 'من آخر تقرير معتمد.',
    en: 'From your latest approved report.',
  ),
}) => RecommendationView(
  recommendation: LearningRecommendation(
    id: 'rec-sample',
    learnerId: 'learner-sample',
    state: state,
    evidenceRefs: const ['#L-2041'],
  ),
  title: title,
  body: body,
);

/// SAMPLE Today.
class FixtureTodayDataSource implements TodayRemoteDataSource {
  const FixtureTodayDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  @override
  Future<TodayView> getLearnerLearningSummary() {
    // Design time: today 7:00 PM Riyadh. Dev menu “Lesson starting now”
    // moves it into the join window so slide-to-join can be tried.
    final start = scenario.lessonNow ? time.startingSoon() : time.todayUtc(16);
    final summary = LearningSummary(
      learnerId: 'learner-sample',
      nextLessonAt: start,
      dueRevisions: 1,
      planState: 'active',
    );
    return scenario.run(
      () => TodayView(
        learnerName: sampleLearnerName,
        summary: summary,
        nextLesson: LessonEntry(
          booking: _booking('b1', start),
          program: _tajweed,
          teacherName: sampleTeacherName,
        ),
        startHere: const WirdTask(
          surah: _mulk,
          fromAyah: 1,
          toAyah: 10,
          kind: WirdTaskKind.review,
          minutes: 10,
          progress: 0.4,
        ),
        wird: const [
          WirdTask(
            surah: _mulk,
            fromAyah: 1,
            toAyah: 10,
            kind: WirdTaskKind.review,
          ),
          WirdTask(
            surah: _mulk,
            fromAyah: 11,
            toAyah: 15,
            kind: WirdTaskKind.memorize,
          ),
        ],
        suggestion: sampleSuggestion(),
        plans: samplePlans(time),
        featuredTeachers: sampleFeaturedTeachers,
      ),
      empty: () => TodayView(learnerName: sampleLearnerName, summary: summary),
    );
  }
}

/// SAMPLE schedule.
class FixtureScheduleDataSource implements ScheduleRemoteDataSource {
  const FixtureScheduleDataSource(this.scenario, this.time, [this.changes]);

  final FixtureScenario scenario;
  final FixtureTime time;

  /// Lesson changes the sample server made (USYD-781).
  final FixtureLessonChanges? changes;

  @override
  Future<ScheduleView> getBookings() => scenario.run(
    () => (changes ?? FixtureLessonChanges()).apply(_sample()),
    empty: () => const ScheduleView(zoneId: 'Asia/Riyadh'),
  );

  ScheduleView _sample() => ScheduleView(
    zoneId: 'Asia/Riyadh',
    upcoming: [
      LessonEntry(
        // Dev “lesson starting now” opens this lesson's join window.
        booking: _booking(
          'b1',
          scenario.lessonNow ? time.startingSoon() : time.dayUtc(0, 16),
        ),
        program: _tajweed,
        teacherName: sampleTeacherName,
        joinMode: JoinMode.embedded,
      ),
      LessonEntry(
        booking: _booking('b2', time.dayUtc(2, 16)),
        program: _memorization,
        joinMode: JoinMode.external,
        providerName: 'Google Meet',
      ),
      LessonEntry(
        booking: _booking(
          'b3',
          time.dayUtc(7, 16),
          status: BookingStatus.reserved,
        ),
        program: _tajweed,
        teacherName: sampleTeacherName,
        joinMode: JoinMode.embedded,
      ),
    ],
    past: [
      LessonEntry(
        booking: _booking(
          'b0',
          time.dayUtc(-5, 16),
          status: BookingStatus.completed,
        ),
        program: _tajweed,
        teacherName: sampleTeacherName,
        joinMode: JoinMode.embedded,
      ),
      LessonEntry(
        booking: _booking(
          'b-1',
          time.dayUtc(-8, 16),
          status: BookingStatus.cancelled,
        ),
        program: _memorization,
        joinMode: JoinMode.external,
        providerName: 'Google Meet',
      ),
    ],
  );
}

/// SAMPLE memory map: juz 30 → 1.
class FixtureMemoryMapDataSource implements MemoryMapRemoteDataSource {
  const FixtureMemoryMapDataSource(this.scenario);

  final FixtureScenario scenario;

  static JuzStatus _status(int juz) => switch (juz) {
    30 || 29 || 28 => JuzStatus.verified,
    27 => JuzStatus.reviewDue,
    26 => JuzStatus.inProgress,
    25 => JuzStatus.strengthen,
    _ => JuzStatus.notStarted,
  };

  @override
  Future<MemoryMapView> getMemoryMap() => scenario.run(
    () => MemoryMapView(
      juz: [
        for (var j = 30; j >= 1; j--) JuzProgress(juz: j, status: _status(j)),
      ],
    ),
    empty: () => const MemoryMapView(juz: []),
  );
}

/// SAMPLE coach suggestions (illustrative model).
class FixtureCoachDataSource implements CoachRemoteDataSource {
  const FixtureCoachDataSource(this.scenario);

  final FixtureScenario scenario;

  @override
  Future<CoachView> postLearningPlansSuggestions() => scenario.run(
    () => CoachView(
      aiAvailable: true,
      suggestions: [
        sampleSuggestion(
          title: const LocalizedText(
            ar: 'مراجعة إضافية للمدود (١٠ د)',
            en: 'Extra madd review (10 min)',
          ),
          body: const LocalizedText(
            ar: 'من تقريرَي ٢ و٥ ديسمبر.',
            en: 'From the 2 and 5 Dec reports.',
          ),
        ),
        sampleSuggestion(
          state: RecommendationState.approved,
          title: const LocalizedText(
            ar: 'النبأ قبل عبس في المراجعة',
            en: 'An-Naba before Abasa',
          ),
          body: const LocalizedText(
            ar: 'حسب تواريخ آخر مراجعة.',
            en: 'By last-review dates.',
          ),
        ),
      ],
    ),
    empty: () => const CoachView(aiAvailable: true),
    errorCode: 'AI_UNAVAILABLE',
  );
}
