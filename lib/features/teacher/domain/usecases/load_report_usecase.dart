import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/teacher/domain/entities/teacher_entities.dart';
import 'package:usayd_flutter/features/teacher/domain/repositories/teacher_repository.dart';

/// Use case over [TeacherRepository.loadReport].
class LoadReportUseCase implements UseCase<ReportDraft, String> {
  const LoadReportUseCase(this._repository);

  final TeacherRepository _repository;

  @override
  Future<ReportDraft> call(String params) => _repository.loadReport(params);
}
