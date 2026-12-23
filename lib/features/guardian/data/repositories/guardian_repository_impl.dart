import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/guardian_entities.dart';
import '../../domain/repositories/guardian_repository.dart';
import '../datasources/guardian_remote_data_source.dart';

/// GuardianRepository backed by [GuardianRemoteDataSource].
class GuardianRepositoryImpl implements GuardianRepository {
  const GuardianRepositoryImpl(this._remote);

  final GuardianRemoteDataSource _remote;

  @override
  Future<GuardianAsk> getMyGuardianAsk() =>
      guardFailure(_remote.getMyGuardianAsk);

  @override
  Future<GuardianAsk> askGuardian({
    required InvitationChannel channel,
    required String contact,
    required List<ConsentPurpose> purposes,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.askGuardian(
      channel: channel,
      contact: contact,
      purposes: purposes,
      idempotencyKey: idempotencyKey,
    ),
  );

  @override
  Future<GuardianAsk> remindGuardian({required String idempotencyKey}) =>
      guardFailure(
        () => _remote.remindGuardian(idempotencyKey: idempotencyKey),
      );

  @override
  Future<GuardianInvitation> getInvitation(String token) =>
      guardFailure(() => _remote.getInvitation(token));

  @override
  Future<GuardianOtpChallenge> requestOtp(String token) =>
      guardFailure(() => _remote.requestOtp(token));

  @override
  Future<GuardianProof> verifyOtp({
    required String token,
    required String code,
  }) => guardFailure(() => _remote.verifyOtp(token: token, code: code));

  @override
  Future<GuardianInvitation> decide({
    required String token,
    required Map<ConsentPurpose, bool> decisions,
    required GuardianProof proof,
    required GuardianDeclaration declaration,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.decide(
      token: token,
      decisions: decisions,
      proof: proof,
      declaration: declaration,
      idempotencyKey: idempotencyKey,
    ),
  );

  @override
  Future<List<GuardianChild>> getChildren() =>
      guardFailure(_remote.getChildren);

  @override
  Future<ConsentReceipt> withdrawConsent(String consentId) =>
      guardFailure(() => _remote.withdrawConsent(consentId));
}
