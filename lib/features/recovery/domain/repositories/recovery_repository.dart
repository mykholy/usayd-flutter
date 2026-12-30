import '../../../../core/contracts/api_contract.dart';

/// Password recovery (USYD-763, UX-AUTH-004). Throws `Failure`; the code
/// uses `INVALID_OTP` or `CODE_EXPIRED` in `errorMessage`, and too many
/// tries are `FailureKind.rateLimited`. Neither call says whether an account
/// exists. Not approved yet.
abstract interface class RecoveryRepository {
  /// Sends a code to [contact] if an account uses it.
  @ProposedApi('USYD-477', 'post__auth_password_reset_request')
  Future<void> requestCode(String contact);

  @ProposedApi('USYD-478', 'post__auth_password_reset_confirm')
  Future<void> reset({
    required String contact,
    required String code,
    required String password,
  });
}
