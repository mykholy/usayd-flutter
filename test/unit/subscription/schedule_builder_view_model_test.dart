import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/checkout_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/subscription_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/schedule_builder_view_model.dart';

class _Repo implements SubscriptionRepository {
  _Repo(this.free);

  final List<DateTime> free;

  @override
  Future<TeacherAvailability> getAvailability({
    required String teacherId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) async => TeacherAvailability(
    teacherId: teacherId,
    teacherZoneId: 'Africa/Cairo',
    learnerZoneId: 'Asia/Riyadh',
    freeSlots: free,
  );

  @override
  Future<PlanCatalog> getCatalog() => throw UnimplementedError();

  @override
  Future<SeriesHold> holdSeries({
    required String planId,
    required PlanTerm term,
    required String teacherId,
    required List<DateTime> startsUtc,
    required String idempotencyKey,
    String? learnerId,
  }) => throw UnimplementedError();

  @override
  Future<void> releaseHold(String holdId) => throw UnimplementedError();

  @override
  Future<CheckoutQuote> requestQuote({
    required String holdId,
    required String idempotencyKey,
  }) => throw UnimplementedError();

  @override
  Future<void> joinWaitlist({String? planId}) => throw UnimplementedError();
}

// Tue 1 Dec 2026, 12:00 UTC.
final _now = DateTime.utc(2026, 12, 1, 12);

/// Every day 16:00 UTC (19:00 Riyadh) for 60 days, minus [busy] days.
List<DateTime> _free({Set<int> busy = const {}}) => [
  for (var d = 1; d < 60; d++)
    if (!busy.contains(d)) DateTime.utc(2026, 12, d, 16),
  DateTime.utc(2026, 12, 1, 17),
];

Future<(ScheduleBuilderViewModel, SubscribeDraft)> _make(
  List<DateTime> free, {
  int lessonsPerMonth = 8,
}) async {
  final draft = SubscribeDraft()..teacherId = 't1';
  final vm = ScheduleBuilderViewModel(
    repository: _Repo(free),
    clock: FixedClock(_now),
    draft: draft,
  );
  await vm.load(lessonsPerMonth: lessonsPerMonth);
  return (vm, draft);
}

void main() {
  tzdata.initializeTimeZones();

  test('starts on the earliest free day with no weekdays picked', () async {
    final (vm, draft) = await _make(_free());
    expect(draft.pattern!.startDay, DateTime.utc(2026, 12, 1));
    expect(vm.view.state.data!.lessons, isEmpty);
    expect(vm.canContinue, isFalse);
  });

  test('the plan sets how many weekdays; one more is refused', () async {
    final (vm, _) = await _make(_free());
    expect(vm.toggleDay(DateTime.monday), isTrue);
    expect(vm.toggleDay(DateTime.thursday), isTrue);
    expect(vm.toggleDay(DateTime.saturday), isFalse);
    expect(vm.view.state.data!.pattern.slots, hasLength(2));
    expect(vm.view.state.data!.lessons, hasLength(8));
    expect(vm.canContinue, isTrue);
    // Taking one off lets another be added, and drops the preview.
    vm.toggleDay(DateTime.thursday);
    expect(vm.view.state.data!.lessons, isEmpty);
    expect(vm.canContinue, isFalse);
  });

  test('a busy date blocks Continue until it is swapped', () async {
    // Mon 7 Dec (day 7) is busy at 19:00.
    final (vm, _) = await _make(_free(busy: {7}), lessonsPerMonth: 4);
    vm.toggleDay(DateTime.monday);
    final check = vm.view.state.data!.check;
    expect(check.conflicts.map((c) => c.index), [0]);
    expect(vm.canContinue, isFalse);

    vm.swap(0, check.conflicts.single.alternatives.first);
    final v = vm.view.state.data!;
    expect(v.check.isClear, isTrue);
    expect(v.lessons.where((l) => l.swapped), hasLength(1));
    expect(vm.canContinue, isTrue);
  });

  test('no free time at all is a no-room state', () async {
    final (vm, _) = await _make(const [], lessonsPerMonth: 4);
    vm.toggleDay(DateTime.monday);
    expect(vm.view.state.data!.check.noRoom, isTrue);
    expect(vm.canContinue, isFalse);
  });

  test('a changed zone recomputes every date', () async {
    final (vm, _) = await _make(_free(), lessonsPerMonth: 4);
    vm.toggleDay(DateTime.monday);
    final before = vm.view.state.data!.lessons.first.learnerLocal.hour;
    vm.setZone('Africa/Cairo');
    final after = vm.view.state.data!.lessons.first.learnerLocal.hour;
    expect(before, 19);
    expect(after, 19); // same wall time, a different instant
    expect(
      vm.view.state.data!.lessons.first.startUtc,
      DateTime.utc(2026, 12, 7, 17),
    );
    expect(vm.view.state.data!.learnerZoneId, 'Africa/Cairo');
  });

  test('going back keeps the choice in the draft', () async {
    final (vm, draft) = await _make(_free(), lessonsPerMonth: 4);
    vm.toggleDay(DateTime.monday);
    vm.save();
    expect(draft.lessons, hasLength(4));
    final again = ScheduleBuilderViewModel(
      repository: _Repo(_free()),
      clock: FixedClock(_now),
      draft: draft,
    );
    await again.load(lessonsPerMonth: 4);
    expect(again.view.state.data!.pattern.slots, hasLength(1));
  });
}
