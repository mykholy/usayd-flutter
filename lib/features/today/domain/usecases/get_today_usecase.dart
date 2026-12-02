import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/today/domain/entities/today_entities.dart';
import 'package:usayd_flutter/features/today/domain/repositories/today_repository.dart';

/// Use case over [TodayRepository.getLearnerLearningSummary].
class GetTodayUseCase implements UseCase<TodayView, NoParams> {
  const GetTodayUseCase(this._repository);

  final TodayRepository _repository;

  @override
  Future<TodayView> call(NoParams params) =>
      _repository.getLearnerLearningSummary();
}
