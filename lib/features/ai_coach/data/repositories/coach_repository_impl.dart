import 'package:usayd_flutter/core/network/failure_mapper.dart';
import 'package:usayd_flutter/features/ai_coach/domain/entities/coach_entities.dart';
import 'package:usayd_flutter/features/ai_coach/domain/repositories/coach_repository.dart';
import '../datasources/coach_remote_data_source.dart';

/// CoachRepository backed by [CoachRemoteDataSource].
class CoachRepositoryImpl implements CoachRepository {
  const CoachRepositoryImpl(this._remote);

  final CoachRemoteDataSource _remote;

  @override
  Future<CoachView> postLearningPlansSuggestions() =>
      guardFailure(() => _remote.postLearningPlansSuggestions());
}
