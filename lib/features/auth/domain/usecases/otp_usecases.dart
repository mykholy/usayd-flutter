import '../../../../core/common/usecase/usecase.dart';
import '../repositories/auth_repository.dart';

/// Contact + code for [VerifyOtpUseCase].
class OtpParams {
  const OtpParams({required this.contact, required this.code});

  final String contact;
  final String code;
}

/// Confirms the sign-up contact with the 6-digit code (API gap).
class VerifyOtpUseCase implements UseCase<void, OtpParams> {
  const VerifyOtpUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<void> call(OtpParams params) =>
      _repository.verifyContact(contact: params.contact, code: params.code);
}

/// Requests a new code (API gap; rate-limited server-side).
class ResendOtpUseCase implements UseCase<void, String> {
  const ResendOtpUseCase(this._repository);

  final AuthRepository _repository;

  @override
  Future<void> call(String params) => _repository.resendCode(params);
}
