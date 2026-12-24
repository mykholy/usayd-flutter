import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/guardian/data/repositories/guardian_repository_impl.dart';
import 'package:usayd_flutter/features/guardian/domain/entities/guardian_entities.dart';
import 'package:usayd_flutter/features/guardian/presentation/view_models/guardian_family_view_model.dart';

class _Clock implements Clock {
  @override
  DateTime nowUtc() => DateTime.utc(2026, 12, 24, 8);
}

void main() {
  late FixtureScenario scenario;
  late FixtureGuardianDataSource source;
  late GuardianFamilyViewModel vm;

  setUp(() {
    scenario = FixtureScenario();
    source = FixtureGuardianDataSource(scenario, FixtureTime(_Clock()));
    vm = GuardianFamilyViewModel(repository: GuardianRepositoryImpl(source));
  });
  tearDown(() => vm.dispose());

  GuardianChild omar() =>
      vm.children.state.data.firstWhere((c) => c.id == 'c1');
  ConsentReceipt lessons() =>
      omar().consents.firstWhere((r) => r.purpose == ConsentPurpose.lessons);

  group('the children', () {
    test('shows each child and what was agreed', () async {
      await vm.load();
      expect(vm.phase.state.data, FamilyPhase.ready);
      expect(vm.children.state.data.map((c) => c.name), ['Omar', 'Mariam']);
      expect(omar().consents, hasLength(2));
    });

    test('no children is empty, not an error', () async {
      scenario.value = FixtureState.empty;
      await vm.load();
      expect(vm.phase.state.data, FamilyPhase.empty);
    });

    test('a failure shows failed', () async {
      scenario.value = FixtureState.error;
      await vm.load();
      expect(vm.phase.state.data, FamilyPhase.failed);
    });
  });

  group('withdrawing', () {
    test('is explained first: nothing happens until confirmed', () async {
      await vm.load();
      vm.beginWithdraw(omar(), lessons());
      expect(vm.withdrawStep.state.data, WithdrawStep.explain);
      expect(source.withdrawn, isEmpty);
      vm.cancelWithdraw();
      expect(vm.withdrawStep.state.data, WithdrawStep.none);
      expect(source.withdrawn, isEmpty);
    });

    test('confirming withdraws it and shows the new state', () async {
      await vm.load();
      vm.beginWithdraw(omar(), lessons());
      await vm.confirmWithdraw();
      expect(vm.withdrawStep.state.data, WithdrawStep.done);
      expect(source.withdrawn, ['r-lessons']);
      expect(lessons().state, ConsentState.revoked);
    });

    test('a consent that is not approved has no withdrawal', () async {
      await vm.load();
      vm.beginWithdraw(omar(), lessons());
      await vm.confirmWithdraw();
      vm.closeWithdraw();
      vm.beginWithdraw(omar(), lessons());
      expect(vm.withdrawStep.state.data, WithdrawStep.none);
    });

    test('confirming without the explanation does nothing', () async {
      await vm.load();
      await vm.confirmWithdraw();
      expect(source.withdrawn, isEmpty);
    });

    test('withdrawn elsewhere (409) still ends with the true state', () async {
      await vm.load();
      vm.beginWithdraw(omar(), lessons());
      await source.withdrawConsent('r-lessons');
      await vm.confirmWithdraw();
      expect(vm.withdrawStep.state.data, WithdrawStep.done);
      expect(lessons().state, ConsentState.revoked);
    });

    test('a failure can be read again and retried', () async {
      await vm.load();
      vm.beginWithdraw(omar(), lessons());
      scenario.value = FixtureState.error;
      await vm.confirmWithdraw();
      expect(vm.withdrawStep.state.data, WithdrawStep.failed);
      scenario.value = FixtureState.data;
      vm.backToExplain();
      expect(vm.withdrawStep.state.data, WithdrawStep.explain);
      await vm.confirmWithdraw();
      expect(vm.withdrawStep.state.data, WithdrawStep.done);
      expect(source.withdrawn, ['r-lessons']);
    });

    test('after a failure it must be read again before another try', () async {
      await vm.load();
      vm.beginWithdraw(omar(), lessons());
      scenario.value = FixtureState.error;
      await vm.confirmWithdraw();
      scenario.value = FixtureState.data;
      await vm.confirmWithdraw();
      expect(vm.withdrawStep.state.data, WithdrawStep.failed);
      expect(source.withdrawn, isEmpty);
    });

    test('a double tap withdraws once', () async {
      await vm.load();
      vm.beginWithdraw(omar(), lessons());
      await Future.wait([vm.confirmWithdraw(), vm.confirmWithdraw()]);
      expect(source.withdrawn, ['r-lessons']);
    });

    test('cancel is ignored while it is working', () async {
      await vm.load();
      vm.beginWithdraw(omar(), lessons());
      final f = vm.confirmWithdraw();
      expect(vm.withdrawStep.state.data, WithdrawStep.working);
      vm.cancelWithdraw();
      expect(vm.withdrawStep.state.data, WithdrawStep.working);
      await f;
      expect(vm.withdrawStep.state.data, WithdrawStep.done);
    });
  });
}
