import '../../../../core/common/usecase/usecase.dart';
import '../entities/registration.dart';
import '../repositories/auth_repository.dart';

/// Creates a learner account; verification follows (code sent).
class RegisterUseCase implements UseCase<void, Registration> {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<void> call(Registration params) => _repository.register(params);
}
