import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/ai_coach/domain/entities/coach_entities.dart';
import 'package:usayd_flutter/features/ai_coach/domain/repositories/coach_repository.dart';

/// Use case over [CoachRepository.postLearningPlansSuggestions].
class GetCoachSuggestionsUseCase implements UseCase<CoachView, NoParams> {
  const GetCoachSuggestionsUseCase(this._repository);

  final CoachRepository _repository;

  @override
  Future<CoachView> call(NoParams params) =>
      _repository.postLearningPlansSuggestions();
}
