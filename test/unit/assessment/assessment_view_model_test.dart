import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/assessment/domain/assessment_entities.dart';
import 'package:usayd_flutter/features/assessment/domain/assessment_repository.dart';
import 'package:usayd_flutter/features/assessment/presentation/view_models/assessment_view_model.dart';

final _now = DateTime.utc(2026, 12, 1);

class _Clock implements Clock {
  @override
  DateTime nowUtc() => _now;
}

AssessmentSlot _slot(String id, int hours, {bool full = false}) =>
    AssessmentSlot(
      id: id,
      startUtc: _now.add(Duration(hours: hours)),
      teacherZoneId: 'Africa/Cairo',
      full: full,
    );

class _Repo implements AssessmentRepository {
  var slots = [_slot('b', 5), _slot('a', 2), _slot('full', 3, full: true)];
  Failure? bookFails;
  final keys = <String>[];
  var waitlist = 0;
  var statusReads = 0;

  @override
  Future<AssessmentStatus> getStatus() async {
    statusReads++;
    return const AssessmentAvailable(
      AssessmentForm(
        levels: [],
        languages: [],
        contact: 'x',
        learnerZoneId: 'Asia/Riyadh',
        minutes: 30,
      ),
    );
  }

  @override
  Future<List<AssessmentSlot>> getSlots({
    required AssessmentAnswers answers,
    String? teacherId,
  }) async => slots;

  @override
  Future<void> joinWaitlist(AssessmentAnswers answers) async => waitlist++;

  @override
  Future<AssessmentBooking> book({
    required AssessmentAnswers answers,
    required String slotId,
    required String idempotencyKey,
  }) async {
    keys.add(idempotencyKey);
    final f = bookFails;
    bookFails = null;
    if (f != null) throw f;
    return AssessmentBooking(
      id: '1',
      startUtc: _now,
      minutes: 30,
      teacherName: 't',
      learnerZoneId: 'Asia/Riyadh',
    );
  }
}

const _answers = AssessmentAnswers(
  goal: AssessmentGoal.hifz,
  levelId: 'new',
  languageId: 'ar',
);

void main() {
  late _Repo repo;
  late AssessmentViewModel vm;
  AssessmentState now() => vm.state.state.data;

  setUp(() {
    repo = _Repo();
    vm = AssessmentViewModel(repository: repo, clock: _Clock());
  });

  Future<void> toConfirm() async {
    vm.answer(_answers);
    await vm.showTimes();
    vm.pick(now().slots!.first);
    vm.next();
    vm.next();
  }

  test('times wait for every answer', () async {
    vm.answer(const AssessmentAnswers(goal: AssessmentGoal.hifz));
    await vm.showTimes();
    expect(now().step, AssessmentStep.about);
  });

  test('walks the steps and books once', () async {
    await toConfirm();
    expect(now().step, AssessmentStep.confirm);
    expect(now().slot!.id, 'a');
    await vm.confirm();
    expect(now().step, AssessmentStep.booked);
    await vm.confirm();
    expect(repo.keys, hasLength(1));
  });

  test('a full slot cannot be picked', () async {
    vm.answer(_answers);
    await vm.showTimes();
    vm.pick(now().slots!.firstWhere((s) => s.full));
    expect(now().slot, isNull);
    vm.next();
    expect(now().step, AssessmentStep.time);
  });

  test('no free time offers the waitlist', () async {
    repo.slots = [_slot('full', 3, full: true)];
    vm.answer(_answers);
    await vm.showTimes();
    expect(vm.noFreeSlot, isTrue);
    await vm.joinWaitlist();
    expect(now().waitlisted, isTrue);
    expect(repo.waitlist, 1);
  });

  test('a taken slot goes back to the times', () async {
    await toConfirm();
    repo.bookFails = const Failure('SLOT_TAKEN');
    await vm.confirm();
    expect(now().step, AssessmentStep.time);
    expect(now().problem, AssessmentProblem.slotTaken);
    expect(now().slot, isNull);
    expect(now().slots, isNotEmpty);
  });

  test('a retry after a fault reuses the key', () async {
    await toConfirm();
    repo.bookFails = const Failure.offline();
    await vm.confirm();
    expect(now().problem, AssessmentProblem.failed);
    await vm.confirm();
    expect(repo.keys.toSet(), hasLength(1));
  });

  test('already used reads the status again', () async {
    await vm.load();
    await toConfirm();
    repo.bookFails = const Failure('ASSESSMENT_USED');
    await vm.confirm();
    expect(repo.statusReads, 2);
  });

  test('back walks one step, then leaves', () async {
    await toConfirm();
    expect(
      [vm.back(), vm.back(), vm.back(), vm.back()],
      [true, true, true, false],
    );
  });
}
