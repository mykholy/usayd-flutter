import '../../../../core/common/models/failure.dart';
import '../../domain/entities/guardian_entities.dart';

/// Remote data source for GuardianRepository (PROPOSED API, USYD-783).
abstract interface class GuardianRemoteDataSource {
  Future<GuardianAsk> getMyGuardianAsk();

  Future<GuardianAsk> askGuardian({
    required InvitationChannel channel,
    required String contact,
    required List<ConsentPurpose> purposes,
    required String idempotencyKey,
  });

  Future<GuardianAsk> remindGuardian({required String idempotencyKey});

  Future<GuardianInvitation> getInvitation(String token);

  Future<GuardianOtpChallenge> requestOtp(String token);

  Future<GuardianProof> verifyOtp({
    required String token,
    required String code,
  });

  Future<GuardianInvitation> decide({
    required String token,
    required Map<ConsentPurpose, bool> decisions,
    required GuardianProof proof,
    required GuardianDeclaration declaration,
    required String idempotencyKey,
  });

  Future<List<GuardianChild>> getChildren();

  Future<ConsentReceipt> withdrawConsent(String consentId);
}

/// Production binding until the endpoints are approved: every call fails with
/// `NOT_INTEGRATED` (no fabricated data).
class PendingGuardianRemoteDataSource implements GuardianRemoteDataSource {
  const PendingGuardianRemoteDataSource();

  @override
  Future<GuardianAsk> getMyGuardianAsk() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<GuardianAsk> askGuardian({
    required InvitationChannel channel,
    required String contact,
    required List<ConsentPurpose> purposes,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<GuardianAsk> remindGuardian({required String idempotencyKey}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<GuardianInvitation> getInvitation(String token) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<GuardianOtpChallenge> requestOtp(String token) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<GuardianProof> verifyOtp({
    required String token,
    required String code,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<GuardianInvitation> decide({
    required String token,
    required Map<ConsentPurpose, bool> decisions,
    required GuardianProof proof,
    required GuardianDeclaration declaration,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<List<GuardianChild>> getChildren() =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<ConsentReceipt> withdrawConsent(String consentId) =>
      Future.error(const Failure.notIntegrated());
}
