import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/teacher/domain/entities/teacher_entities.dart';
import 'package:usayd_flutter/features/teacher/domain/repositories/teacher_repository.dart';

/// Use case over [TeacherRepository.saveLocalDraft].
class SaveLocalReportDraftUseCase implements UseCase<void, ReportDraft> {
  const SaveLocalReportDraftUseCase(this._repository);

  final TeacherRepository _repository;

  @override
  Future<void> call(ReportDraft params) => _repository.saveLocalDraft(params);
}
