import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/guardian/domain/repositories/guardian_repository.dart';

enum InvitationPhase {
  loading,
  intro, // who the child is and what the guardian would agree to
  otp, // the one-time code
  decide, // choose per purpose and sign
  submitting,
  done,
  alreadyDecided,
  expired, // 410, or expired/revoked in the state
  failed,
}

enum OtpError { none, wrong, tooMany, failed }

/// USYD-783 · the guardian opens the link (USYD-488), verifies by OTP, signs
/// the declaration and decides each purpose (USYD-489). The invitation token
/// is a secret: it lives only in this object, never in state, logs or
/// routes' names. The verification proof is opaque and never shown.
///
/// A purpose is never pre-granted: every one needs an explicit choice. One
/// Idempotency-Key per decision (choices and declared name): a retry reuses
/// it, a changed choice is a new decision.
class GuardianInvitationViewModel {
  GuardianInvitationViewModel({
    required GuardianRepository repository,
    required String token,

    /// The declaration text version. The text is the owner's (O-04); until
    /// they approve it the sample says so.
    this.declarationVersion = 'unapproved-draft',
  }) : _repository = repository,
       _token = token;

  final GuardianRepository _repository;
  final String _token;
  final String declarationVersion;
  bool _isDisposed = false;

  GuardianProof? _proof;
  String _key = newIdempotencyKey();
  String? _keyFor;

  final GenericCubit<InvitationPhase> phase = GenericCubit(
    InvitationPhase.loading,
  );
  final GenericCubit<GuardianInvitation?> invitation = GenericCubit(null);
  final GenericCubit<GuardianOtpChallenge?> challenge = GenericCubit(null);
  final GenericCubit<OtpError> otpError = GenericCubit(OtpError.none);

  /// What the guardian chose so far, per purpose.
  final GenericCubit<Map<ConsentPurpose, bool>> choices = GenericCubit(
    const {},
  );
  final GenericCubit<bool> ready = GenericCubit(false);

  String fullName = '';
  bool agreed = false;
  Failure? lastFailure;

  bool get verified => _proof != null;

  /// True when at least one purpose was granted (for the closing message).
  bool get grantedAny => choices.state.data.values.any((g) => g);

  Future<void> load() async {
    phase.onUpdateData(InvitationPhase.loading);
    try {
      final i = await _repository.getInvitation(_token);
      if (_isDisposed) return;
      invitation.onUpdateData(i);
      phase.onUpdateData(switch (i.state) {
        InvitationState.sent || InvitationState.opened => InvitationPhase.intro,
        InvitationState.decided => InvitationPhase.alreadyDecided,
        InvitationState.expired ||
        InvitationState.revoked => InvitationPhase.expired,
      });
    } on Failure catch (f) {
      _fail(f);
    }
  }

  /// Asks for the code (and again, if it did not arrive).
  Future<void> requestCode() async {
    final now = phase.state.data;
    if (now != InvitationPhase.intro && now != InvitationPhase.otp) return;
    otpError.onUpdateData(OtpError.none);
    try {
      final c = await _repository.requestOtp(_token);
      if (_isDisposed) return;
      challenge.onUpdateData(c);
      phase.onUpdateData(InvitationPhase.otp);
    } on Failure catch (f) {
      if (f.code == 410) return _fail(f);
      if (_isDisposed) return;
      lastFailure = f;
      otpError.onUpdateData(
        f.kind == FailureKind.rateLimited ? OtpError.tooMany : OtpError.failed,
      );
      if (now == InvitationPhase.intro) phase.onUpdateData(InvitationPhase.otp);
    }
  }

  Future<void> submitCode(String code) async {
    if (phase.state.data != InvitationPhase.otp) return;
    final c = code.trim();
    if (c.isEmpty) {
      otpError.onUpdateData(OtpError.wrong);
      return;
    }
    otpError.onUpdateData(OtpError.none);
    try {
      _proof = await _repository.verifyOtp(token: _token, code: c);
      if (_isDisposed) return;
      phase.onUpdateData(InvitationPhase.decide);
    } on Failure catch (f) {
      if (f.code == 410) return _fail(f);
      if (_isDisposed) return;
      lastFailure = f;
      otpError.onUpdateData(switch (f.kind) {
        FailureKind.validation => OtpError.wrong,
        FailureKind.rateLimited => OtpError.tooMany,
        _ => OtpError.failed,
      });
    }
  }

  void choose(ConsentPurpose purpose, {required bool granted}) {
    choices.onUpdateData({...choices.state.data, purpose: granted});
    _refresh();
  }

  void setName(String value) {
    fullName = value;
    _refresh();
  }

  void setAgreed({required bool value}) {
    agreed = value;
    _refresh();
  }

  void _refresh() => ready.onUpdateData(canSubmit);

  /// Every purpose chosen, the declaration signed and confirmed, the code
  /// verified.
  bool get canSubmit {
    final i = invitation.state.data;
    if (i == null || _proof == null) return false;
    final c = choices.state.data;
    return phase.state.data == InvitationPhase.decide &&
        i.purposes.every(c.containsKey) &&
        fullName.trim().length >= 2 &&
        agreed;
  }

  String get _decision {
    final c = choices.state.data;
    final parts = [for (final e in c.entries) '${e.key.name}=${e.value}']
      ..sort();
    return '${parts.join(',')}|${fullName.trim()}';
  }

  Future<void> submit() async {
    if (!canSubmit) return;
    if (_keyFor != _decision) {
      _key = newIdempotencyKey();
      _keyFor = _decision;
    }
    phase.onUpdateData(InvitationPhase.submitting);
    try {
      await _repository.decide(
        token: _token,
        decisions: Map.of(choices.state.data),
        proof: _proof!,
        declaration: GuardianDeclaration(
          fullName: fullName.trim(),
          version: declarationVersion,
        ),
        idempotencyKey: _key,
      );
      if (_isDisposed) return;
      _proof = null;
      phase.onUpdateData(InvitationPhase.done);
    } on Failure catch (f) {
      if (f.code == 409) {
        if (_isDisposed) return;
        phase.onUpdateData(InvitationPhase.alreadyDecided);
      } else {
        _fail(f);
      }
    }
  }

  /// Tries again where it failed: the same decision keeps its key.
  Future<void> retry() async {
    if (verified) {
      phase.onUpdateData(InvitationPhase.decide);
      return;
    }
    await load();
  }

  void _fail(Failure f) {
    if (_isDisposed) return;
    lastFailure = f;
    phase.onUpdateData(
      f.code == 410 ? InvitationPhase.expired : InvitationPhase.failed,
    );
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _proof = null;
    fullName = '';
    phase.close();
    invitation.close();
    challenge.close();
    otpError.close();
    choices.close();
    ready.close();
  }
}
