import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/idempotency_key.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/guardian/domain/repositories/guardian_repository.dart';

enum AskPhase {
  loading,
  form, // no invitation yet: ask for the guardian's contact
  sending,
  pending, // sent: Remind is offered
  approved,
  declined, // a kind message, no reason
  expired, // Remind sends it again
  failed,
}

enum RemindOutcome { idle, sending, sent, tooSoon, failed }

enum AskFormError { none, contactEmpty, contactInvalid }

/// USYD-783 · what a child sees where an adult would see Pay: “Ask your
/// guardian”. Sends one invitation (USYD-487), or shows the pending one with
/// Remind (rate-limited by the server). The child never sees a price, and
/// never sees why a guardian said no.
///
/// One Idempotency-Key per decision: a retry of the same contact reuses it;
/// a different contact or channel is a new decision.
class AskGuardianViewModel {
  AskGuardianViewModel({required GuardianRepository repository})
    : _repository = repository;

  final GuardianRepository _repository;
  bool _isDisposed = false;

  String _sendKey = newIdempotencyKey();
  String? _sendKeyFor;
  String _remindKey = newIdempotencyKey();

  final GenericCubit<AskPhase> phase = GenericCubit(AskPhase.loading);
  final GenericCubit<GuardianAsk?> ask = GenericCubit(null);
  final GenericCubit<RemindOutcome> remindOutcome = GenericCubit(
    RemindOutcome.idle,
  );
  final GenericCubit<AskFormError> formError = GenericCubit(AskFormError.none);

  InvitationChannel channel = InvitationChannel.email;
  String contact = '';

  /// What the child asks the guardian to agree to. Lessons is the one that
  /// matters for buying; the guardian can still decline each purpose.
  final Set<ConsentPurpose> purposes = {ConsentPurpose.lessons};

  Failure? lastFailure;
  bool _failedOnSend = false;

  /// When the server said “too soon”: how long to wait, as it told us.
  Duration? waitBeforeRemind;

  Future<void> load() async {
    phase.onUpdateData(AskPhase.loading);
    try {
      final a = await _repository.getMyGuardianAsk();
      if (_isDisposed) return;
      ask.onUpdateData(a);
      phase.onUpdateData(_phaseOf(a.status));
    } on Failure catch (f) {
      _fail(f);
    }
  }

  AskPhase _phaseOf(GuardianAskStatus s) => switch (s) {
    GuardianAskStatus.none => AskPhase.form,
    GuardianAskStatus.pending => AskPhase.pending,
    GuardianAskStatus.approved => AskPhase.approved,
    GuardianAskStatus.declined => AskPhase.declined,
    GuardianAskStatus.expired => AskPhase.expired,
  };

  void setChannel(InvitationChannel value) {
    if (value == channel) return;
    channel = value;
    formError.onUpdateData(AskFormError.none);
  }

  void setContact(String value) {
    contact = value;
    formError.onUpdateData(AskFormError.none);
  }

  /// A convenience check; the server validates again (422).
  AskFormError _check() {
    final c = contact.trim();
    if (c.isEmpty) return AskFormError.contactEmpty;
    final ok = switch (channel) {
      InvitationChannel.email => RegExp(
        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
      ).hasMatch(c),
      InvitationChannel.sms => RegExp(r'^\+?[0-9 ]{7,15}$').hasMatch(c),
    };
    return ok ? AskFormError.none : AskFormError.contactInvalid;
  }

  String get _decision {
    final p = [for (final x in purposes) x.name]..sort();
    return '${channel.name}|${contact.trim()}|${p.join(',')}';
  }

  Future<void> send() async {
    if (phase.state.data != AskPhase.form) return;
    final error = _check();
    formError.onUpdateData(error);
    if (error != AskFormError.none || purposes.isEmpty) return;
    if (_sendKeyFor != _decision) {
      _sendKey = newIdempotencyKey();
      _sendKeyFor = _decision;
    }
    phase.onUpdateData(AskPhase.sending);
    try {
      final a = await _repository.askGuardian(
        channel: channel,
        contact: contact.trim(),
        purposes: purposes.toList(),
        idempotencyKey: _sendKey,
      );
      if (_isDisposed) return;
      // The full contact is not kept after it was sent.
      contact = '';
      _sendKeyFor = null;
      ask.onUpdateData(a);
      phase.onUpdateData(_phaseOf(a.status));
    } on Failure catch (f) {
      if (_isDisposed) return;
      lastFailure = f;
      if (f.kind == FailureKind.validation) {
        // The server did not accept the contact: fix it and send again.
        formError.onUpdateData(AskFormError.contactInvalid);
        phase.onUpdateData(AskPhase.form);
      } else {
        _failedOnSend = true;
        phase.onUpdateData(AskPhase.failed);
      }
    }
  }

  /// Sends the invitation again (pending or expired). The server limits how
  /// often (429); the app only shows its answer.
  Future<void> remind() async {
    final now = phase.state.data;
    if (now != AskPhase.pending && now != AskPhase.expired) return;
    if (remindOutcome.state.data == RemindOutcome.sending) return;
    remindOutcome.onUpdateData(RemindOutcome.sending);
    try {
      final a = await _repository.remindGuardian(idempotencyKey: _remindKey);
      if (_isDisposed) return;
      _remindKey = newIdempotencyKey();
      waitBeforeRemind = null;
      ask.onUpdateData(a);
      phase.onUpdateData(_phaseOf(a.status));
      remindOutcome.onUpdateData(RemindOutcome.sent);
    } on Failure catch (f) {
      if (_isDisposed) return;
      lastFailure = f;
      waitBeforeRemind = f.retryAfter;
      remindOutcome.onUpdateData(
        f.kind == FailureKind.rateLimited
            ? RemindOutcome.tooSoon
            : RemindOutcome.failed,
      );
    }
  }

  /// After a failure: back to the form with what was typed (and the same
  /// key), or load again.
  Future<void> retry() async {
    if (_failedOnSend) {
      _failedOnSend = false;
      phase.onUpdateData(AskPhase.form);
      return;
    }
    await load();
  }

  void _fail(Failure f) {
    if (_isDisposed) return;
    lastFailure = f;
    phase.onUpdateData(AskPhase.failed);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    contact = '';
    phase.close();
    ask.close();
    remindOutcome.close();
    formError.close();
  }
}
