import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/guardian/data/datasources/guardian_remote_data_source.dart';
import 'package:usayd_flutter/features/guardian/data/repositories/guardian_repository_impl.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';

class _Clock implements Clock {
  @override
  DateTime nowUtc() => DateTime.utc(2026, 12, 24, 8);
}

const _declaration = GuardianDeclaration(fullName: 'Guardian', version: 'v1');
const _proof = GuardianProof('p');

void main() {
  late FixtureGuardianDataSource source;
  late GuardianRepositoryImpl repo;

  setUp(() {
    source = FixtureGuardianDataSource(
      FixtureScenario(),
      FixtureTime(_Clock()),
    );
    repo = GuardianRepositoryImpl(source);
  });

  group('the child', () {
    test('asks once per decision: the same key never sends twice', () async {
      Future<GuardianAsk> ask() => repo.askGuardian(
        channel: InvitationChannel.email,
        contact: 'guardian@mail.com',
        purposes: const [ConsentPurpose.lessons],
        idempotencyKey: 'k1',
      );
      final first = await ask();
      final again = await ask();
      expect(source.sentContacts, ['guardian@mail.com']);
      expect(again.invitationId, first.invitationId);
      expect(first.status, GuardianAskStatus.pending);
    });

    test('only a masked contact comes back', () async {
      final ask = await repo.askGuardian(
        channel: InvitationChannel.sms,
        contact: '+966501234567',
        purposes: const [ConsentPurpose.lessons],
        idempotencyKey: 'k',
      );
      expect(ask.contactHint, isNot(contains('501234')));
      expect(ask.contactHint, endsWith('4567'));
    });

    test('a reminder too soon is rate limited, with the wait', () async {
      source.askStatus = GuardianAskStatus.pending;
      source.remindTooSoon = true;
      await expectLater(
        repo.remindGuardian(idempotencyKey: 'r'),
        throwsA(
          isA<Failure>()
              .having((f) => f.kind, 'kind', FailureKind.rateLimited)
              .having((f) => f.retryAfter, 'retryAfter', isNotNull),
        ),
      );
    });
  });

  group('the guardian', () {
    test('an expired link is 410', () async {
      source.invitationState = InvitationState.expired;
      await expectLater(
        repo.getInvitation('t'),
        throwsA(isA<Failure>().having((f) => f.code, 'code', 410)),
      );
    });

    test('a wrong code is a validation failure and gives no proof', () async {
      await expectLater(
        repo.verifyOtp(token: 't', code: '000000'),
        throwsA(
          isA<Failure>().having((f) => f.kind, 'kind', FailureKind.validation),
        ),
      );
    });

    test('a decision shows on the child: granted → approved', () async {
      source.askStatus = GuardianAskStatus.pending;
      await repo.decide(
        token: 't',
        decisions: const {
          ConsentPurpose.lessons: true,
          ConsentPurpose.recording: false,
        },
        proof: _proof,
        declaration: _declaration,
        idempotencyKey: 'd',
      );
      expect(
        (await repo.getMyGuardianAsk()).status,
        GuardianAskStatus.approved,
      );
    });

    test('declining everything → the child sees declined, no reason', () async {
      source.askStatus = GuardianAskStatus.pending;
      await repo.decide(
        token: 't',
        decisions: const {ConsentPurpose.lessons: false},
        proof: _proof,
        declaration: _declaration,
        idempotencyKey: 'd',
      );
      final ask = await repo.getMyGuardianAsk();
      expect(ask.status, GuardianAskStatus.declined);
    });

    test('deciding twice is a conflict', () async {
      Future<GuardianInvitation> decide() => repo.decide(
        token: 't',
        decisions: const {ConsentPurpose.lessons: true},
        proof: _proof,
        declaration: _declaration,
        idempotencyKey: 'd',
      );
      await decide();
      await expectLater(
        decide(),
        throwsA(isA<Failure>().having((f) => f.code, 'code', 409)),
      );
    });
  });

  group('consent', () {
    test('withdrawing revokes it; withdrawing again is a conflict', () async {
      final revoked = await repo.withdrawConsent('r-lessons');
      expect(revoked.state, ConsentState.revoked);
      await expectLater(
        repo.withdrawConsent('r-lessons'),
        throwsA(isA<Failure>().having((f) => f.code, 'code', 409)),
      );
    });

    test('an unknown consent is forbidden, never "not found"', () async {
      await expectLater(
        repo.withdrawConsent('nope'),
        throwsA(
          isA<Failure>().having((f) => f.kind, 'kind', FailureKind.forbidden),
        ),
      );
    });
  });

  test('production binding is NOT_INTEGRATED, with no data', () async {
    const repo = GuardianRepositoryImpl(PendingGuardianRemoteDataSource());
    await expectLater(
      repo.getChildren(),
      throwsA(
        isA<Failure>().having((f) => f.kind, 'kind', FailureKind.notIntegrated),
      ),
    );
  });
}
