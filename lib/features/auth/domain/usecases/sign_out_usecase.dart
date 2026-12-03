import '../../../../core/common/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// Signs out on this device.
class SignOutUseCase implements UseCase<void, NoParams> {
  const SignOutUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<void> call(NoParams params) => _repository.signOut();
}
