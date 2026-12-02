import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/repositories/schedule_repository.dart';

/// Use case over [ScheduleRepository.getBookings].
class GetScheduleUseCase implements UseCase<ScheduleView, NoParams> {
  const GetScheduleUseCase(this._repository);

  final ScheduleRepository _repository;

  @override
  Future<ScheduleView> call(NoParams params) => _repository.getBookings();
}
