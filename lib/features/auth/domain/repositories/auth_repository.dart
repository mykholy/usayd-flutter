import '../../../../core/contracts/api_contract.dart';
import '../../../../core/contracts/user_profile.dart';
import '../entities/bootstrap_outcome.dart';
import '../entities/registration.dart';

/// Session port. Tokens live only in secure storage. Throws `Failure`.
abstract interface class AuthRepository {
  /// Read tokens → refresh → profile (preferences load separately).
  @OperationId('post__auth_refresh')
  Future<BootstrapOutcome> bootstrap();

  /// Never reveals whether the account exists; 429 → cooldown.
  @OperationId('post__auth_login')
  Future<UserProfile> signIn({
    required String contact,
    required String password,
  });

  /// Learner sign-up (UX-AUTH-001). 409 CONTACT_ALREADY_REGISTERED and 422
  /// field errors surface as `Failure`.
  @OperationId('post__auth_register')
  Future<void> register(Registration registration);

  /// Confirms the contact with the 6-digit code (FR-IAM-001). 422
  /// INVALID_OTP for a wrong code; 429 after 5 attempts per hour.
  @ApiGap('No verify-contact operation in openapi.yaml or the proposed spec.')
  Future<void> verifyContact({required String contact, required String code});

  /// Sends a new code (rate-limited server-side).
  @ApiGap('No resend-code operation in openapi.yaml or the proposed spec.')
  Future<void> resendCode(String contact);

  /// Clears tokens and cache on this device. Server `logout` (P-39) and
  /// `unregisterDevice` (P-38) are PROPOSED and not called.
  Future<void> signOut();
}
