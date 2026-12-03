import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/teacher/domain/entities/teacher_entities.dart';
import 'package:usayd_flutter/features/teacher/domain/repositories/teacher_repository.dart';

/// Use case over [TeacherRepository.getBookings].
class GetTeacherDayUseCase implements UseCase<TeacherDayView, NoParams> {
  const GetTeacherDayUseCase(this._repository);

  final TeacherRepository _repository;

  @override
  Future<TeacherDayView> call(NoParams params) => _repository.getBookings();
}
