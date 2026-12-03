import '../../../../core/common/usecase/usecase.dart';
import '../entities/bootstrap_outcome.dart';
import '../repositories/auth_repository.dart';

/// Restores the session at launch.
class BootstrapSessionUseCase implements UseCase<BootstrapOutcome, NoParams> {
  const BootstrapSessionUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<BootstrapOutcome> call(NoParams params) => _repository.bootstrap();
}
