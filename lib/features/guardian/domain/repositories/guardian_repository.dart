import '../../../../core/contracts/api_contract.dart';
import '../entities/guardian_entities.dart';

/// Data port for minors and guardians (USYD-783, O-04). Nothing here is
/// approved: production binds a data source that reports `NOT_INTEGRATED`.
/// Throws `Failure` (410 `INVITATION_EXPIRED`, 409 `STATE_CONFLICT`, 429).
abstract interface class GuardianRepository {
  // ── The child ────────────────────────────────────────────────────────────

  /// The child's own invitation, if any. The contract has no read for it
  /// (gap G15); without one the app cannot show “pending” after a restart.
  @ProposedApi('USYD-771', 'get__v1_me_guardian_invitation')
  Future<GuardianAsk> getMyGuardianAsk();

  /// Invites a guardian (`createGuardianInvitation`, USYD-487). The same
  /// [idempotencyKey] on a retry never sends twice; a different contact or
  /// purpose is a new decision with a new key.
  @ProposedApi('USYD-487', 'createGuardianInvitation')
  Future<GuardianAsk> askGuardian({
    required InvitationChannel channel,
    required String contact,
    required List<ConsentPurpose> purposes,
    required String idempotencyKey,
  });

  /// Sends the pending invitation again. The learner side has no operation
  /// for it (505 is the admin resend), so this is a proposed gap (G15).
  /// Rate-limited by the server (429).
  @ProposedApi('USYD-771', 'post__v1_me_guardian_invitation_remind')
  Future<GuardianAsk> remindGuardian({required String idempotencyKey});

  // ── The guardian, by link ────────────────────────────────────────────────

  /// Opens the invitation (`getGuardianInvitation`, USYD-488). 410 means it
  /// expired.
  @ProposedApi('USYD-488', 'getGuardianInvitation')
  Future<GuardianInvitation> getInvitation(String token);

  /// Sends the one-time code to the guardian's contact. The OTP operations
  /// are not in the contract yet (O-04 verification method; gap G17).
  @ProposedApi('USYD-771', 'post__v1_guardian_invitations_token_otp')
  Future<GuardianOtpChallenge> requestOtp(String token);

  @ProposedApi('USYD-771', 'post__v1_guardian_invitations_token_otp_verify')
  Future<GuardianProof> verifyOtp({
    required String token,
    required String code,
  });

  /// Grants or declines each purpose (`decideGuardianConsent`, USYD-489;
  /// recorded as consent receipts, USYD-342). One [idempotencyKey] per
  /// decision.
  @ProposedApi('USYD-489', 'decideGuardianConsent')
  Future<GuardianInvitation> decide({
    required String token,
    required Map<ConsentPurpose, bool> decisions,
    required GuardianProof proof,
    required GuardianDeclaration declaration,
    required String idempotencyKey,
  });

  // ── The guardian's account ───────────────────────────────────────────────

  /// The guardian's children and what was agreed for each. No operation for
  /// it yet (gap G18).
  @ProposedApi('USYD-771', 'get__v1_me_children')
  Future<List<GuardianChild>> getChildren();

  /// Withdraws one consent (USYD-343). What happens to the child's lessons
  /// is the owner's decision (D11); the server decides, the app only shows.
  @OperationId('post__consents__consentId__withdraw')
  Future<ConsentReceipt> withdrawConsent(String consentId);
}
