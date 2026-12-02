import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/kids/domain/repositories/kids_repository.dart';

/// Checks the guardian PIN before guardian-only settings (Q-PIN open).
class VerifyGuardianPinUseCase implements UseCase<bool, String> {
  const VerifyGuardianPinUseCase(this._verifier);

  final GuardianPinVerifier _verifier;

  @override
  Future<bool> call(String params) => _verifier.verify(params);
}
