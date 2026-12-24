/// What a guardian agrees to, per purpose (the contract's `purposes`).
enum ConsentPurpose { lessons, recording, competitions, aiProcessing }

/// How the invitation reaches the guardian (`channel` in the contract).
enum InvitationChannel { email, sms }

/// How the *child* sees their request to a guardian. Deliberately has no
/// reason: when a guardian declines, the child is told kindly and nothing
/// more (USYD-783). `declined` is not in the proposed contract yet (C-12).
enum GuardianAskStatus { none, pending, approved, declined, expired }

/// The child's side of an invitation (USYD-487, and the proposed read G15).
class GuardianAsk {
  const GuardianAsk({
    required this.status,
    this.invitationId,
    this.channel,
    this.contactHint,
    this.sentUtc,
  });

  const GuardianAsk.none() : this(status: GuardianAskStatus.none);

  final GuardianAskStatus status;
  final String? invitationId;
  final InvitationChannel? channel;

  /// The guardian's contact as the server masks it (`m***@mail.com`). The
  /// app never keeps the full contact after sending.
  final String? contactHint;
  final DateTime? sentUtc;
}

/// The invitation's state on the guardian's side (`GuardianInvitation.state`).
enum InvitationState { sent, opened, decided, expired, revoked }

/// What the guardian sees when they open the link (USYD-488).
class GuardianInvitation {
  const GuardianInvitation({
    required this.id,
    required this.state,
    required this.expiresUtc,
    required this.purposes,
    required this.childName,
    this.policyVersions = const {},
  });

  final String id;
  final InvitationState state;
  final DateTime expiresUtc;
  final List<ConsentPurpose> purposes;

  /// Who the child is. Not in the proposed schema yet (G16): without it the
  /// guardian could not see who they are agreeing for.
  final String childName;

  /// The policy text version each purpose is recorded against.
  final Map<ConsentPurpose, String> policyVersions;
}

/// The code was sent to the guardian; only a masked destination is shown.
class GuardianOtpChallenge {
  const GuardianOtpChallenge({required this.destinationHint});

  final String destinationHint;
}

/// Proof that the guardian's contact was verified. Opaque: its shape depends
/// on the verification method the owner picks (O-04). Never shown, logged or
/// persisted.
class GuardianProof {
  const GuardianProof(this.value);

  final String value;
}

/// The electronic declaration the guardian signed (owner choice in O-04):
/// their typed full name against a text version. The text itself is the
/// owner's.
class GuardianDeclaration {
  const GuardianDeclaration({required this.fullName, required this.version});

  final String fullName;
  final String version;
}

/// `ConsentReceipt.state` in the contract.
enum ConsentState { pending, approved, revoked, expired }

/// One recorded consent (USYD-342), withdrawable (USYD-343).
class ConsentReceipt {
  const ConsentReceipt({
    required this.id,
    required this.purpose,
    required this.state,
    this.policyVersion,
    this.verifiedUtc,
  });

  final String id;
  final ConsentPurpose purpose;
  final ConsentState state;
  final String? policyVersion;
  final DateTime? verifiedUtc;

  bool get canWithdraw => state == ConsentState.approved;
}

/// A child of this guardian, with what the guardian has agreed to.
class GuardianChild {
  const GuardianChild({
    required this.id,
    required this.name,
    this.consents = const [],
  });

  final String id;
  final String name;
  final List<ConsentReceipt> consents;

  /// Lessons may be bought for this child only with an approved `lessons`
  /// consent (proposed rule under O-04; the server has the last word).
  bool get canEnrol => consents.any(
    (c) =>
        c.purpose == ConsentPurpose.lessons && c.state == ConsentState.approved,
  );
}
