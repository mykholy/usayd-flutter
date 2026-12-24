import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_guardian_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_time.dart';
import 'package:usayd_flutter/features/guardian/data/repositories/guardian_repository_impl.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/learner_ref.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/renewal_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/subscription_entities.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/learner_switcher_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/resubscribe_prefill.dart';

class _Clock implements Clock {
  @override
  DateTime nowUtc() => DateTime.utc(2026, 12, 24, 8);
}

const _selection = SubscribeSelection(
  planId: 'plan-steady',
  term: PlanTerm.monthly,
);

/// USYD-783 · who a guardian is buying for.
void main() {
  late FixtureScenario scenario;
  late FixtureGuardianDataSource source;
  late SubscribeDraft draft;

  LearnerSwitcherViewModel make({bool flag = true}) => LearnerSwitcherViewModel(
    repository: GuardianRepositoryImpl(source),
    flags: FeatureFlags(guardianConsentV1: flag),
    draft: draft,
  );

  setUp(() {
    scenario = FixtureScenario();
    source = FixtureGuardianDataSource(scenario, FixtureTime(_Clock()));
    draft = SubscribeDraft();
  });

  void fill() => draft
    ..selection = _selection
    ..teacherId = 't1'
    ..teacherName = 'Sample teacher'
    ..learnerZoneId = 'Asia/Riyadh'
    ..takenStarts = {DateTime.utc(2027)}
    ..pattern = WeeklyPattern(slots: const [], startDay: DateTime.utc(2027))
    ..lessons = [
      PlannedLesson(
        index: 0,
        startUtc: DateTime.utc(2027),
        learnerLocal: DateTime.utc(2027),
        teacherLocal: DateTime.utc(2027),
      ),
    ];

  void expectClean() {
    expect(draft.selection, isNull);
    expect(draft.teacherId, isNull);
    expect(draft.teacherName, isNull);
    expect(draft.learnerZoneId, isNull);
    expect(draft.takenStarts, isEmpty);
    expect(draft.pattern, isNull);
    expect(draft.lessons, isEmpty);
  }

  test('starts on “myself”; only an approved child can be picked', () async {
    final vm = make();
    await vm.load();
    expect(draft.forChild.state.data, isNull);
    final [omar, mariam] = vm.children.state.data;
    vm.pick(mariam);
    expect(draft.forChild.state.data, isNull);
    vm.pick(omar);
    expect(draft.forChild.state.data?.id, 'c1');
  });

  test('another learner starts a clean purchase', () async {
    final vm = make();
    await vm.load();
    fill();
    vm.pick(vm.children.state.data.first);
    expectClean();
    fill();
    vm.pick(vm.children.state.data.first);
    expect(draft.teacherId, 't1', reason: 'the same child keeps the choices');
    vm.pickSelf();
    expectClean();
  });

  test('a withdrawn consent falls back to “myself”', () async {
    final vm = make();
    await vm.load();
    vm.pick(vm.children.state.data.first);
    fill();
    await source.withdrawConsent('r-lessons');
    await vm.load();
    expect(draft.forChild.state.data, isNull);
    expectClean();
  });

  test('a failed read says so and keeps the choice', () async {
    final vm = make();
    await vm.load();
    vm.pick(vm.children.state.data.first);
    scenario.value = FixtureState.error;
    await vm.load();
    expect(vm.failed.state.data, isTrue);
    expect(draft.forChild.state.data?.id, 'c1');
  });

  test('flag off: nothing is read', () async {
    scenario.value = FixtureState.error;
    final vm = make(flag: false);
    await vm.load();
    expect(vm.failed.state.data, isFalse);
    expect(vm.children.state.data, isEmpty);
  });

  test('sign-out leaves nothing behind', () {
    draft.pickLearner(const LearnerRef(id: 'c1', name: 'Omar'));
    fill();
    draft.reset();
    expect(draft.forChild.state.data, isNull);
    expectClean();
  });

  test('resubscribe buys for whoever the server offered it to', () {
    draft.pickLearner(const LearnerRef(id: 'c1', name: 'Omar'));
    prefillResubscribe(
      draft,
      const ResubscribeOffer(
        selection: _selection,
        teacherId: 't1',
        teacherName: 'Sample teacher',
      ),
    );
    expect(draft.forChild.state.data, isNull);
    prefillResubscribe(
      draft,
      const ResubscribeOffer(
        selection: _selection,
        teacherId: 't1',
        teacherName: 'Sample teacher',
        learner: LearnerRef(id: 'c1', name: 'Omar'),
      ),
    );
    expect(draft.forChild.state.data?.id, 'c1');
    expect(draft.selection, _selection);
  });
}
