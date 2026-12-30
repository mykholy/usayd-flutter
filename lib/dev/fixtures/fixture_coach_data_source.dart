import '../../core/contracts/api_contract.dart';
import '../../core/contracts/learning_models.dart';
import '../../features/ai_coach/data/datasources/coach_remote_data_source.dart';
import '../../features/ai_coach/domain/entities/coach_entities.dart';
import 'fixture_learning_data_sources.dart';
import 'fixture_scenario.dart';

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
