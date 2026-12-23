import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/guardian/data/repositories/guardian_repository_impl.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/guardian/presentation/view_models/ask_guardian_view_model.dart';

class _Clock implements Clock {
  @override
  DateTime nowUtc() => DateTime.utc(2026, 12, 24, 8);
}

/// Records the key of every attempt, including the ones that fail.
class _Recording extends GuardianRepositoryImpl {
  _Recording(super.remote);

  final sendKeys = <String>[];
  final remindKeys = <String>[];

  @override
  Future<GuardianAsk> askGuardian({
    required InvitationChannel channel,
    required String contact,
    required List<ConsentPurpose> purposes,
    required String idempotencyKey,
  }) {
    sendKeys.add(idempotencyKey);
    return super.askGuardian(
      channel: channel,
      contact: contact,
      purposes: purposes,
      idempotencyKey: idempotencyKey,
    );
  }

  @override
  Future<GuardianAsk> remindGuardian({required String idempotencyKey}) {
    remindKeys.add(idempotencyKey);
    return super.remindGuardian(idempotencyKey: idempotencyKey);
  }
}

void main() {
  late FixtureScenario scenario;
  late FixtureGuardianDataSource source;
  late _Recording repo;
  late AskGuardianViewModel vm;

  AskGuardianViewModel make() {
    scenario = FixtureScenario();
    source = FixtureGuardianDataSource(scenario, FixtureTime(_Clock()));
    repo = _Recording(source);
    return AskGuardianViewModel(repository: repo);
  }

  setUp(() => vm = make());
  tearDown(() => vm.dispose());

  Future<void> loadAs(GuardianAskStatus s) async {
    source.askStatus = s;
    await vm.load();
  }

  group('what the child sees on opening', () {
    final cases = {
      GuardianAskStatus.none: AskPhase.form,
      GuardianAskStatus.pending: AskPhase.pending,
      GuardianAskStatus.approved: AskPhase.approved,
      GuardianAskStatus.declined: AskPhase.declined,
      GuardianAskStatus.expired: AskPhase.expired,
    };
    for (final e in cases.entries) {
      test('${e.key.name} → ${e.value.name}', () async {
        await loadAs(e.key);
        expect(vm.phase.state.data, e.value);
      });
    }

    test('a failure shows failed, and retry loads again', () async {
      scenario.value = FixtureState.error;
      await vm.load();
      expect(vm.phase.state.data, AskPhase.failed);
      scenario.value = FixtureState.data;
      await vm.retry();
      expect(vm.phase.state.data, AskPhase.form);
    });
  });

  group('sending the invitation', () {
    Future<void> fill([String contact = 'guardian@mail.com']) async {
      await vm.load();
      vm.setContact(contact);
    }

    test('sends once and shows pending; the contact is not kept', () async {
      await fill();
      await vm.send();
      expect(vm.phase.state.data, AskPhase.pending);
      expect(source.sentContacts, ['guardian@mail.com']);
      expect(vm.contact, isEmpty);
      expect(vm.ask.state.data!.contactHint, isNot(contains('guardian')));
    });

    test('an empty contact asks again and sends nothing', () async {
      await fill('  ');
      await vm.send();
      expect(vm.formError.state.data, AskFormError.contactEmpty);
      expect(repo.sendKeys, isEmpty);
    });

    test('an e-mail that is not one sends nothing', () async {
      await fill('not-an-email');
      await vm.send();
      expect(vm.formError.state.data, AskFormError.contactInvalid);
      expect(repo.sendKeys, isEmpty);
    });

    test('a phone number is checked for a text message', () async {
      await vm.load();
      vm.setChannel(InvitationChannel.sms);
      vm.setContact('+966501234567');
      await vm.send();
      expect(vm.phase.state.data, AskPhase.pending);
      vm.dispose();
      vm = make();
      await vm.load();
      vm.setChannel(InvitationChannel.sms);
      vm.setContact('abc');
      await vm.send();
      expect(vm.formError.state.data, AskFormError.contactInvalid);
    });

    test('a retry of the same decision reuses its key', () async {
      await fill();
      scenario.value = FixtureState.error;
      await vm.send();
      expect(vm.phase.state.data, AskPhase.failed);
      scenario.value = FixtureState.data;
      await vm.retry();
      await vm.send();
      expect(repo.sendKeys, hasLength(2));
      expect(repo.sendKeys[0], repo.sendKeys[1]);
      expect(source.sentContacts, hasLength(1));
    });

    test('a different contact is a new decision with a new key', () async {
      await fill('a@mail.com');
      scenario.value = FixtureState.error;
      await vm.send();
      scenario.value = FixtureState.data;
      await vm.retry();
      vm.setContact('b@mail.com');
      await vm.send();
      expect(repo.sendKeys[0], isNot(repo.sendKeys[1]));
    });

    test('a failed send keeps what was typed', () async {
      await fill();
      scenario.value = FixtureState.error;
      await vm.send();
      expect(vm.phase.state.data, AskPhase.failed);
      expect(vm.contact, 'guardian@mail.com');
    });

    test('a contact the server refuses goes back to the form', () async {
      await fill();
      source.rejectContact = true;
      await vm.send();
      expect(vm.phase.state.data, AskPhase.form);
      expect(vm.formError.state.data, AskFormError.contactInvalid);
      expect(vm.contact, 'guardian@mail.com');
    });

    test('sending is ignored outside the form', () async {
      await loadAs(GuardianAskStatus.pending);
      vm.setContact('guardian@mail.com');
      await vm.send();
      expect(repo.sendKeys, isEmpty);
    });
  });

  group('Remind', () {
    test('sends again and rotates the key for the next one', () async {
      await loadAs(GuardianAskStatus.pending);
      await vm.remind();
      expect(vm.remindOutcome.state.data, RemindOutcome.sent);
      await vm.remind();
      expect(repo.remindKeys, hasLength(2));
      expect(repo.remindKeys[0], isNot(repo.remindKeys[1]));
    });

    test('a failed reminder is retried with the same key', () async {
      await loadAs(GuardianAskStatus.pending);
      scenario.value = FixtureState.error;
      await vm.remind();
      expect(vm.remindOutcome.state.data, RemindOutcome.failed);
      scenario.value = FixtureState.data;
      await vm.remind();
      expect(repo.remindKeys[0], repo.remindKeys[1]);
    });

    test('too soon: the server says so and how long, the app waits', () async {
      await loadAs(GuardianAskStatus.pending);
      source.remindTooSoon = true;
      await vm.remind();
      expect(vm.remindOutcome.state.data, RemindOutcome.tooSoon);
      expect(vm.waitBeforeRemind, const Duration(hours: 1));
      expect(vm.phase.state.data, AskPhase.pending);
    });

    test('a double tap sends one reminder', () async {
      await loadAs(GuardianAskStatus.pending);
      final a = vm.remind();
      final b = vm.remind();
      await Future.wait([a, b]);
      expect(repo.remindKeys, hasLength(1));
    });

    test('an expired invitation can be sent again', () async {
      await loadAs(GuardianAskStatus.expired);
      await vm.remind();
      expect(repo.remindKeys, hasLength(1));
    });

    test(
      'nothing to remind when there is no invitation or it was decided',
      () async {
        for (final s in [
          GuardianAskStatus.none,
          GuardianAskStatus.approved,
          GuardianAskStatus.declined,
        ]) {
          vm.dispose();
          vm = make();
          await loadAs(s);
          await vm.remind();
          expect(repo.remindKeys, isEmpty, reason: s.name);
        }
      },
    );
  });

  test('the guardian deciding shows on the child, without a reason', () async {
    await loadAs(GuardianAskStatus.pending);
    await repo.decide(
      token: 't',
      decisions: const {ConsentPurpose.lessons: false},
      proof: const GuardianProof('p'),
      declaration: const GuardianDeclaration(fullName: 'G', version: 'v'),
      idempotencyKey: 'k',
    );
    await vm.load();
    expect(vm.phase.state.data, AskPhase.declined);
    // The child's entity has no reason field at all: a compile-time fact.
    expect(vm.ask.state.data!.status, GuardianAskStatus.declined);
  });
}
