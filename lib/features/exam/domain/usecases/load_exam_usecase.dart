import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/exam/domain/entities/exam_entities.dart';
import 'package:usayd_flutter/features/exam/domain/repositories/exam_repository.dart';

/// Use case over [ExamRepository.loadAttempt].
class LoadExamUseCase implements UseCase<ExamView, String> {
  const LoadExamUseCase(this._repository);

  final ExamRepository _repository;

  @override
  Future<ExamView> call(String params) => _repository.loadAttempt(params);
}
