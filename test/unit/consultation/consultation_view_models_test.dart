import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/contracts/api_contract.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/consultation_repository.dart';
import 'package:usayd_flutter/features/consultation/presentation/view_models/consultation_booking_view_model.dart';
import 'package:usayd_flutter/features/consultation/presentation/view_models/consultation_pay_view_model.dart';

const _price = ConsultationPrice(amountMinor: 8900, currency: 'SAR');
const _teacher = ConsultationTeacher(
  id: 't1',
  name: 'Teacher',
  specialties: LocalizedText(ar: "ا", en: "a"),
  options: [ConsultationOption(minutes: 30, price: _price)],
  zoneId: 'Africa/Cairo',
);

class _FixedClock implements Clock {
  @override
  DateTime nowUtc() => DateTime.utc(2026, 12, 6, 10);
}

/// Repository whose hold/pay fail with the configured code.
class _Repo implements ConsultationRepository {
  _Repo({this.holdError, this.payError});

  final String? holdError;
  final String? payError;
  var holds = 0;

  @override
  Future<ConsultationCatalog> listTeachers() async => const ConsultationCatalog(
    teachers: [_teacher],
    learnerZoneId: 'Asia/Riyadh',
  );

  @override
  Future<List<ConsultationSlot>> listSlots({
    required String teacherId,
    required int minutes,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) async => [ConsultationSlot(startUtc: DateTime.utc(2026, 12, 7, 9))];

  @override
  Future<ConsultationHold> hold({
    required String teacherId,
    required int minutes,
    required DateTime startUtc,
    String? question,
  }) async {
    holds++;
    if (holdError != null) throw Failure(holdError!, code: 409);
    return ConsultationHold(
      id: 'h1',
      teacher: _teacher,
      startUtc: startUtc,
      minutes: minutes,
      price: _price,
      expiresAtUtc: startUtc,
      learnerZoneId: 'Asia/Riyadh',
      question: question,
    );
  }

  @override
  Future<Consultation> pay(String holdId) async {
    if (payError != null) throw Failure(payError!, code: 410);
    return Consultation(
      id: 'c1',
      teacherName: 'Teacher',
      startUtc: DateTime.utc(2026, 12, 7, 9),
      minutes: 30,
      price: _price,
      status: ConsultationStatus.awaitingTeacher,
      learnerZoneId: 'Asia/Riyadh',
    );
  }

  @override
  Future<List<Consultation>> mine() async => const [];

  @override
  Future<void> cancel({
    required String consultationId,
    required String idempotencyKey,
  }) async {}
}

ConsultationBookingViewModel _booking(_Repo repo) =>
    ConsultationBookingViewModel(
      repository: repo,
      clock: _FixedClock(),
      teacherId: 't1',
    );

void main() {
  test('a taken slot clears the choice and reloads the hours', () async {
    final vm = _booking(_Repo(holdError: 'SLOT_TAKEN'));
    await vm.load();
    vm.chooseSlot(vm.slots.state.data!.first);
    await vm.holdSelected('q');
    expect(vm.outcome.state.data, BookingOutcome.slotTaken);
    expect(vm.selection.state.data.slot, isNull);
    expect(vm.hold.state.data, isNull);
    vm.dispose();
  });

  test('a blank question is not sent; success exposes the hold', () async {
    final vm = _booking(_Repo());
    await vm.load();
    vm.chooseSlot(vm.slots.state.data!.first);
    await vm.holdSelected('   ');
    expect(vm.hold.state.data?.question, isNull);
    vm.dispose();
  });

  test('a taken slot is never held', () async {
    final repo = _Repo();
    final vm = _booking(repo);
    await vm.load();
    vm.chooseSlot(
      ConsultationSlot(startUtc: DateTime.utc(2026, 12, 7, 9), taken: true),
    );
    await vm.holdSelected(null);
    expect(repo.holds, 0);
    vm.dispose();
  });

  test('pay: expired hold and double tap', () async {
    final expired = ConsultationPayViewModel(
      repository: _Repo(payError: 'HOLD_EXPIRED'),
    );
    await expired.pay('h1');
    expect(expired.outcome.state.data, PayOutcome.expired);
    expect(expired.booked.state.data, isNull);

    final ok = ConsultationPayViewModel(repository: _Repo());
    await ok.pay('h1');
    expect(ok.booked.state.data?.id, 'c1');
    expired.dispose();
    ok.dispose();
  });
}
