import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/guardian/data/repositories/guardian_repository_impl.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/guardian/presentation/view_models/guardian_invitation_view_model.dart';

class _Clock implements Clock {
  @override
  DateTime nowUtc() => DateTime.utc(2026, 12, 24, 8);
}

class _Recording extends GuardianRepositoryImpl {
  _Recording(super.remote);

  final keys = <String>[];
  final sent = <Map<ConsentPurpose, bool>>[];
  final names = <String>[];

  @override
  Future<GuardianInvitation> decide({
    required String token,
    required Map<ConsentPurpose, bool> decisions,
    required GuardianProof proof,
    required GuardianDeclaration declaration,
    required String idempotencyKey,
  }) {
    keys.add(idempotencyKey);
    sent.add(Map.of(decisions));
    names.add(declaration.fullName);
    return super.decide(
      token: token,
      decisions: decisions,
      proof: proof,
      declaration: declaration,
      idempotencyKey: idempotencyKey,
    );
  }
}

const _all = ConsentPurpose.values;

void main() {
  late FixtureScenario scenario;
  late FixtureGuardianDataSource source;
  late _Recording repo;
  late GuardianInvitationViewModel vm;

  GuardianInvitationViewModel make() {
    scenario = FixtureScenario();
    source = FixtureGuardianDataSource(scenario, FixtureTime(_Clock()));
    repo = _Recording(source);
    return GuardianInvitationViewModel(repository: repo, token: 'secret-token');
  }

  setUp(() => vm = make());
  tearDown(() => vm.dispose());

  /// Opens, asks for the code and verifies it: ready to decide.
  Future<void> toDecide() async {
    await vm.load();
    await vm.requestCode();
    await vm.submitCode(source.otpCode);
  }

  void chooseAll({bool granted = true}) {
    for (final p in _all) {
      vm.choose(p, granted: granted);
    }
  }

  void sign([String name = 'Guardian Name']) {
    vm.setName(name);
    vm.setAgreed(value: true);
  }

  group('opening the link', () {
    test('a new invitation shows who and what', () async {
      await vm.load();
      expect(vm.phase.state.data, InvitationPhase.intro);
      expect(vm.invitation.state.data!.childName, 'Omar');
      expect(vm.invitation.state.data!.purposes, _all);
    });

    test('opened once already still shows the intro', () async {
      source.invitationState = InvitationState.opened;
      await vm.load();
      expect(vm.phase.state.data, InvitationPhase.intro);
    });

    test('expired (410) shows expired', () async {
      source.invitationState = InvitationState.expired;
      await vm.load();
      expect(vm.phase.state.data, InvitationPhase.expired);
    });

    test('a revoked invitation shows expired', () async {
      source.invitationState = InvitationState.revoked;
      await vm.load();
      expect(vm.phase.state.data, InvitationPhase.expired);
    });

    test('already decided says so', () async {
      source.invitationState = InvitationState.decided;
      await vm.load();
      expect(vm.phase.state.data, InvitationPhase.alreadyDecided);
    });

    test('a failure shows failed, and retry loads again', () async {
      scenario.value = FixtureState.error;
      await vm.load();
      expect(vm.phase.state.data, InvitationPhase.failed);
      scenario.value = FixtureState.data;
      await vm.retry();
      expect(vm.phase.state.data, InvitationPhase.intro);
    });
  });

  group('the one-time code', () {
    test('the code goes to a masked contact', () async {
      await vm.load();
      await vm.requestCode();
      expect(vm.phase.state.data, InvitationPhase.otp);
      expect(vm.challenge.state.data!.destinationHint, 'g***@mail.com');
      expect(source.otpRequests, 1);
    });

    test('a wrong code stays on the code step and says so', () async {
      await vm.load();
      await vm.requestCode();
      await vm.submitCode('000000');
      expect(vm.phase.state.data, InvitationPhase.otp);
      expect(vm.otpError.state.data, OtpError.wrong);
      expect(vm.verified, isFalse);
    });

    test('an empty code is wrong without asking the server', () async {
      await vm.load();
      await vm.requestCode();
      await vm.submitCode('  ');
      expect(vm.otpError.state.data, OtpError.wrong);
    });

    test('the right code verifies and opens the decision', () async {
      await toDecide();
      expect(vm.phase.state.data, InvitationPhase.decide);
      expect(vm.verified, isTrue);
    });

    test(
      'asking again too soon says too many, and stays on the code',
      () async {
        await vm.load();
        await vm.requestCode();
        source.otpTooMany = true;
        await vm.requestCode();
        expect(vm.otpError.state.data, OtpError.tooMany);
        expect(vm.phase.state.data, InvitationPhase.otp);
      },
    );

    test('the link expires while the code is asked for', () async {
      await vm.load();
      source.invitationState = InvitationState.expired;
      await vm.requestCode();
      expect(vm.phase.state.data, InvitationPhase.expired);
    });

    test('the link expires while the code is typed', () async {
      await vm.load();
      await vm.requestCode();
      source.invitationState = InvitationState.expired;
      await vm.submitCode(source.otpCode);
      expect(vm.phase.state.data, InvitationPhase.expired);
    });

    test('a code before the intro cannot skip it', () async {
      await vm.load();
      await vm.submitCode(source.otpCode);
      expect(vm.phase.state.data, InvitationPhase.intro);
      expect(vm.verified, isFalse);
    });
  });

  group('deciding', () {
    test('nothing is pre-granted: every purpose needs a choice', () async {
      await toDecide();
      sign();
      expect(vm.canSubmit, isFalse);
      for (final p in _all.take(3)) {
        vm.choose(p, granted: true);
      }
      expect(vm.canSubmit, isFalse);
      vm.choose(_all.last, granted: false);
      expect(vm.canSubmit, isTrue);
    });

    test('a name and the confirmation are both needed', () async {
      await toDecide();
      chooseAll();
      expect(vm.canSubmit, isFalse);
      vm.setName('Guardian Name');
      expect(vm.canSubmit, isFalse);
      vm.setAgreed(value: true);
      expect(vm.canSubmit, isTrue);
      vm.setName(' ');
      expect(vm.canSubmit, isFalse);
    });

    test('the ready flag follows', () async {
      await toDecide();
      expect(vm.ready.state.data, isFalse);
      chooseAll();
      sign();
      expect(vm.ready.state.data, isTrue);
    });

    test('without the code nothing can be sent', () async {
      await vm.load();
      chooseAll();
      sign();
      expect(vm.canSubmit, isFalse);
      await vm.submit();
      expect(repo.keys, isEmpty);
    });

    test('sends exactly what was chosen, signed, once', () async {
      await toDecide();
      vm.choose(ConsentPurpose.lessons, granted: true);
      vm.choose(ConsentPurpose.recording, granted: false);
      vm.choose(ConsentPurpose.competitions, granted: false);
      vm.choose(ConsentPurpose.aiProcessing, granted: true);
      sign('  Guardian Name ');
      await vm.submit();
      expect(vm.phase.state.data, InvitationPhase.done);
      expect(repo.sent.single, {
        ConsentPurpose.lessons: true,
        ConsentPurpose.recording: false,
        ConsentPurpose.competitions: false,
        ConsentPurpose.aiProcessing: true,
      });
      expect(repo.names.single, 'Guardian Name');
      expect(source.lastDeclaration!.version, 'unapproved-draft');
      expect(vm.grantedAny, isTrue);
    });

    test('a double tap decides once', () async {
      await toDecide();
      chooseAll();
      sign();
      await Future.wait([vm.submit(), vm.submit()]);
      expect(repo.keys, hasLength(1));
    });

    test(
      'after it is done the proof is gone and nothing is sent again',
      () async {
        await toDecide();
        chooseAll();
        sign();
        await vm.submit();
        expect(vm.verified, isFalse);
        await vm.submit();
        expect(repo.keys, hasLength(1));
      },
    );

    test('declining everything is a decision too', () async {
      await toDecide();
      chooseAll(granted: false);
      sign();
      await vm.submit();
      expect(vm.phase.state.data, InvitationPhase.done);
      expect(vm.grantedAny, isFalse);
    });

    test('a retry of the same decision reuses its key', () async {
      await toDecide();
      chooseAll();
      sign();
      scenario.value = FixtureState.error;
      await vm.submit();
      expect(vm.phase.state.data, InvitationPhase.failed);
      scenario.value = FixtureState.data;
      await vm.retry();
      await vm.submit();
      expect(repo.keys, hasLength(2));
      expect(repo.keys[0], repo.keys[1]);
    });

    test('a changed choice is a new decision with a new key', () async {
      await toDecide();
      chooseAll();
      sign();
      scenario.value = FixtureState.error;
      await vm.submit();
      scenario.value = FixtureState.data;
      await vm.retry();
      vm.choose(ConsentPurpose.recording, granted: false);
      await vm.submit();
      expect(repo.keys[0], isNot(repo.keys[1]));
    });

    test('a changed name is a new decision with a new key', () async {
      await toDecide();
      chooseAll();
      sign('A Name');
      scenario.value = FixtureState.error;
      await vm.submit();
      scenario.value = FixtureState.data;
      await vm.retry();
      vm.setName('B Name');
      await vm.submit();
      expect(repo.keys[0], isNot(repo.keys[1]));
    });

    test('decided elsewhere (409) says already decided', () async {
      await toDecide();
      chooseAll();
      sign();
      source.decisionConflicts = true;
      await vm.submit();
      expect(vm.phase.state.data, InvitationPhase.alreadyDecided);
    });

    test('expired while deciding (410) says expired', () async {
      await toDecide();
      chooseAll();
      sign();
      source.invitationState = InvitationState.expired;
      await vm.submit();
      expect(vm.phase.state.data, InvitationPhase.expired);
    });
  });
}
