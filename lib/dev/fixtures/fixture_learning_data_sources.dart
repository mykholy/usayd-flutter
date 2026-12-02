import '../../core/contracts/api_contract.dart';
import '../../core/contracts/learning_models.dart';
import '../../core/contracts/shared_views.dart';
import '../../features/today/data/datasources/today_remote_data_source.dart';
import '../../features/today/domain/entities/today_entities.dart';
import 'fixture_home_catalog.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

const _mulk = LocalizedText(ar: 'الملك', en: 'Al-Mulk');
const _tajweed = LocalizedText(ar: 'تجويد', en: 'Tajweed');

Booking _booking(String id, DateTime start) => Booking(
  id: id,
  learnerId: 'learner-sample',
  teacherId: 'teacher-sample',
  lessonId: 'lesson-$id',
  startAt: start,
  endAt: start.add(const Duration(minutes: 45)),
  timezone: 'Asia/Riyadh',
  status: BookingStatus.confirmed,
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
