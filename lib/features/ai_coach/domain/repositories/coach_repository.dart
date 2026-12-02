import '../../../../core/contracts/api_contract.dart';
import '../entities/coach_entities.dart';

/// Data port for the coach.
abstract interface class CoachRepository {
  @OperationId('post__learning_plans_suggestions')
  Future<CoachView> postLearningPlansSuggestions();
}
