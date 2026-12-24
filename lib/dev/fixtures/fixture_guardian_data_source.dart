import '../../core/common/models/failure.dart';
import '../../features/guardian/data/datasources/guardian_remote_data_source.dart';
import '../../features/guardian/domain/entities/guardian_entities.dart';
import 'fixture_guardian_sample.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// SAMPLE guardian backend (dev flavor only). Not approved data: the
/// verification method, the declaration and what a withdrawal does are the
/// owner's decisions (O-04, D11). Every state here is made up and written,
/// never computed from real children.
///
/// The child's side and the guardian's side share one invitation, so a
/// decision made by the guardian shows on the child's “Ask your guardian”.
class FixtureGuardianDataSource implements GuardianRemoteDataSource {
  FixtureGuardianDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  /// The child's request when the app opens (tests).
  GuardianAskStatus askStatus = GuardianAskStatus.none;

  /// Tests: the next reminder is refused as too soon (429).
  bool remindTooSoon = false;

  /// What the guardian's link shows. `expired` answers 410.
  InvitationState invitationState = InvitationState.sent;

  /// The code the sample guardian receives.
  String otpCode = '123456';

  /// Tests: the server refuses the contact it was given (422).
  bool rejectContact = false;

  /// Tests: the code cannot be sent again so soon (429).
  bool otpTooMany = false;

  /// Tests: the next decision finds the invitation already decided (409).
  bool decisionConflicts = false;

  /// Tests: the children cannot be read (other samples still can).
  bool failChildren = false;

  /// What the sample server holds for each child.
  final List<GuardianChild> children = sampleGuardianChildren();

  // What happened, for tests.
  final sentContacts = <String>[];
  final sentKeys = <String>[];
  final remindKeys = <String>[];
  final decideKeys = <String>[];
  final withdrawn = <String>[];
  Map<ConsentPurpose, bool>? lastDecisions;
  GuardianDeclaration? lastDeclaration;
  var otpRequests = 0;

  final _byKey = <String, GuardianAsk>{};
  GuardianAsk? _ask;

  GuardianAsk get _current => _ask ??= GuardianAsk(
    status: askStatus,
    invitationId: askStatus == GuardianAskStatus.none ? null : 'inv-1',
    channel: askStatus == GuardianAskStatus.none
        ? null
        : InvitationChannel.email,
    contactHint: askStatus == GuardianAskStatus.none ? null : 'g***@mail.com',
    sentUtc: askStatus == GuardianAskStatus.none ? null : time.todayUtc(8),
  );

  @override
  Future<GuardianAsk> getMyGuardianAsk() => scenario.run(() => _current);

  @override
  Future<GuardianAsk> askGuardian({
    required InvitationChannel channel,
    required String contact,
    required List<ConsentPurpose> purposes,
    required String idempotencyKey,
  }) => scenario.run(() {
    if (rejectContact) {
      throw const Failure(
        'VALIDATION_FAILED',
        code: 422,
        kind: FailureKind.validation,
        fields: {'contact': 'INVALID'},
      );
    }
    final first = _byKey[idempotencyKey];
    if (first != null) return first;
    sentContacts.add(contact);
    sentKeys.add(idempotencyKey);
    final sent = GuardianAsk(
      status: GuardianAskStatus.pending,
      invitationId: 'inv-${sentKeys.length}',
      channel: channel,
      contactHint: maskContact(contact),
      sentUtc: time.todayUtc(9),
    );
    _byKey[idempotencyKey] = _ask = sent;
    return sent;
  });

  @override
  Future<GuardianAsk> remindGuardian({required String idempotencyKey}) =>
      scenario.run(() {
        remindKeys.add(idempotencyKey);
        if (remindTooSoon) {
          throw const Failure(
            'TOO_MANY_REMINDERS',
            code: 429,
            kind: FailureKind.rateLimited,
            retryAfter: Duration(hours: 1),
          );
        }
        final now = _current;
        return _ask = GuardianAsk(
          status: now.status,
          invitationId: now.invitationId,
          channel: now.channel,
          contactHint: now.contactHint,
          sentUtc: time.todayUtc(10),
        );
      });

  @override
  Future<GuardianInvitation> getInvitation(String token) => scenario.run(() {
    if (invitationState == InvitationState.expired) {
      throw const Failure('INVITATION_EXPIRED', code: 410);
    }
    return sampleInvitation(time, invitationState);
  });

  @override
  Future<GuardianOtpChallenge> requestOtp(String token) => scenario.run(() {
    otpRequests++;
    if (invitationState == InvitationState.expired) {
      throw const Failure('INVITATION_EXPIRED', code: 410);
    }
    if (otpTooMany) {
      throw const Failure(
        'TOO_MANY_CODES',
        code: 429,
        kind: FailureKind.rateLimited,
        retryAfter: Duration(minutes: 1),
      );
    }
    return const GuardianOtpChallenge(destinationHint: 'g***@mail.com');
  });

  @override
  Future<GuardianProof> verifyOtp({
    required String token,
    required String code,
  }) => scenario.run(() {
    if (invitationState == InvitationState.expired) {
      throw const Failure('INVITATION_EXPIRED', code: 410);
    }
    if (code != otpCode) {
      throw const Failure(
        'OTP_INVALID',
        code: 422,
        kind: FailureKind.validation,
        fields: {'code': 'OTP_INVALID'},
      );
    }
    return const GuardianProof('sample-proof');
  });

  @override
  Future<GuardianInvitation> decide({
    required String token,
    required Map<ConsentPurpose, bool> decisions,
    required GuardianProof proof,
    required GuardianDeclaration declaration,
    required String idempotencyKey,
  }) {
    // Recorded before the scenario runs so a failed send still shows its key.
    decideKeys.add(idempotencyKey);
    return scenario.run(() {
      if (invitationState == InvitationState.expired) {
        throw const Failure('INVITATION_EXPIRED', code: 410);
      }
      if (decisionConflicts || invitationState == InvitationState.decided) {
        throw const Failure(
          'STATE_CONFLICT',
          code: 409,
          kind: FailureKind.conflict,
        );
      }
      lastDecisions = Map.of(decisions);
      lastDeclaration = declaration;
      invitationState = InvitationState.decided;
      final granted = decisions.values.any((g) => g);
      final now = _current;
      _ask = GuardianAsk(
        status: granted
            ? GuardianAskStatus.approved
            : GuardianAskStatus.declined,
        invitationId: now.invitationId,
        channel: now.channel,
        contactHint: now.contactHint,
        sentUtc: now.sentUtc,
      );
      return sampleInvitation(time, InvitationState.decided);
    });
  }

  @override
  Future<List<GuardianChild>> getChildren() => scenario.run(() {
    if (failChildren) throw const Failure('UNAVAILABLE', code: 503);
    return List.of(children);
  }, empty: () => const []);

  @override
  Future<ConsentReceipt> withdrawConsent(String consentId) => scenario.run(() {
    for (var i = 0; i < children.length; i++) {
      final c = children[i];
      for (final r in c.consents) {
        if (r.id != consentId) continue;
        if (!r.canWithdraw) {
          throw const Failure(
            'STATE_CONFLICT',
            code: 409,
            kind: FailureKind.conflict,
          );
        }
        final revoked = ConsentReceipt(
          id: r.id,
          purpose: r.purpose,
          state: ConsentState.revoked,
          policyVersion: r.policyVersion,
          verifiedUtc: r.verifiedUtc,
        );
        withdrawn.add(consentId);
        children[i] = GuardianChild(
          id: c.id,
          name: c.name,
          consents: [for (final x in c.consents) x.id == r.id ? revoked : x],
        );
        return revoked;
      }
    }
    throw const Failure.forbidden();
  });
}
