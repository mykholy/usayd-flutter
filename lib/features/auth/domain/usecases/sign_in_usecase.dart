import '../../../../core/common/usecase/usecase.dart';
import '../../../../core/contracts/user_profile.dart';
import '../repositories/auth_repository.dart';

/// Credentials for [SignInUseCase].
class SignInParams {
  const SignInParams({required this.contact, required this.password});

  final String contact;
  final String password;
}

/// Password sign-in.
class SignInUseCase implements UseCase<UserProfile, SignInParams> {
  const SignInUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<UserProfile> call(SignInParams params) => _repository.signIn(
    contact: params.contact.trim(),
    password: params.password,
  );
}
