import '../../core/common/models/failure.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/schedule/data/datasources/lesson_change_remote_data_source.dart';
import '../../features/schedule/domain/entities/lesson_change_entities.dart';
import 'fixture_lesson_change_state.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// SAMPLE lesson changes (dev flavor only). The cancel window, the approval
/// rule and the slots are made up here so the app never has to decide them
/// (O-02, USYD-770 D13 are undecided).
class FixtureLessonChangeDataSource implements LessonChangeRemoteDataSource {
  FixtureLessonChangeDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;
  final changes = FixtureLessonChanges();

  /// Dev menu and tests: the state a request is in when it is read.
  RescheduleRequestStatus requestStatus = RescheduleRequestStatus.pending;

  /// Tests: the next cancel finds the previewed outcome has changed.
  bool outcomeChangesOnConfirm = false;

  /// Tests: somebody took these times meanwhile.
  final takenSlots = <DateTime>{};

  /// Tests: the makeup offer ran out.
  bool offerExpired = false;

  /// Credits left, and what the server allows when there are none.
  int credits = 3;
  bool canTopUp = false;
  bool canChangePlan = true;

  final _cancelByKey = <String, CancelResult>{};
  final _rescheduleByKey = <String, RescheduleResult>{};
  var _n = 0;

  /// SAMPLE rule: a lesson that starts within 24 hours is “late” to cancel
  /// (the credit is used); within 72 hours a move needs the teacher.
  DateTime _startOf(String id) => switch (id) {
    'b1' => time.dayUtc(0, 16),
    'b2' => time.dayUtc(2, 16),
    _ => time.dayUtc(7, 16),
  };

  bool _late(String id) =>
      _startOf(id).difference(time.clock.nowUtc()) < const Duration(hours: 24);

  bool _approval(String id) =>
      _startOf(id).difference(time.clock.nowUtc()) < const Duration(hours: 72);

  @override
  Future<LessonManage> getManage(String bookingId) => scenario.run(() {
    final open =
        !changes.cancelled.contains(bookingId) &&
        bookingId != 'b-1' &&
        bookingId != 'b0';
    final req = changes.requests[bookingId];
    return LessonManage(
      bookingId: bookingId,
      canCancel: open,
      canReschedule: open && req?.status != RescheduleRequestStatus.pending,
      request: req == null
          ? null
          : RescheduleRequest(
              id: req.id,
              status: requestStatus,
              requestedStartUtc: req.requestedStartUtc,
              alternatives: requestStatus == RescheduleRequestStatus.declined
                  ? [time.dayUtc(3, 14), time.dayUtc(4, 14)]
                  : const [],
            ),
      makeupOfferId: bookingId == 'b-1' && !changes.keptOffers.contains('m1')
          ? 'm1'
          : null,
      outcomeNote: bookingId == 'b-1'
          ? const LocalizedText(
              ar: 'تعذّر على المعلم الحضور، وأُعيد رصيد الحصة تلقائيًا.',
              en: 'The teacher could not attend. Your credit was returned.',
            )
          : null,
    );
  });

  CreditOutcome _outcome(String id) =>
      _late(id) ? CreditOutcome.used : CreditOutcome.returned;

  @override
  Future<CancelPreview> previewCancel(String bookingId) => scenario.run(
    () => CancelPreview(
      id: 'pv-$bookingId-${_outcome(bookingId).name}',
      outcome: _outcome(bookingId),
      explain: _outcome(bookingId) == CreditOutcome.used
          ? const LocalizedText(
              ar: 'الإلغاء متأخر، فيُستهلك رصيد الحصة.',
              en: 'This is a late cancellation, so the lesson credit is used.',
            )
          : const LocalizedText(
              ar: 'الإلغاء في الوقت المسموح، فيعود رصيد الحصة.',
              en: 'You are cancelling in time, so the credit comes back.',
            ),
    ),
  );

  @override
  Future<CancelResult> cancel({
    required String bookingId,
    required String previewId,
    required String idempotencyKey,
  }) => scenario.run(() {
    final again = _cancelByKey[idempotencyKey];
    if (again != null) return again;
    if (outcomeChangesOnConfirm) {
      outcomeChangesOnConfirm = false;
      throw const Failure(
        'OUTCOME_CHANGED',
        code: 409,
        kind: FailureKind.conflict,
      );
    }
    changes.cancelled.add(bookingId);
    return _cancelByKey[idempotencyKey] = CancelResult(
      outcome: _outcome(bookingId),
    );
  });

  List<DateTime> _slots() => [
    for (var d = 1; d <= 10; d++)
      for (final h in const [13, 14, 16, 17])
        if (!takenSlots.contains(time.dayUtc(d, h))) time.dayUtc(d, h),
  ];

  @override
  Future<SlotOptions> getRescheduleSlots({
    required String bookingId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => scenario.run(
    () => SlotOptions(
      learnerZoneId: 'Asia/Riyadh',
      teacherZoneId: 'Africa/Cairo',
      slots: [
        for (final s in _slots())
          if (!s.isBefore(fromUtc) && s.isBefore(toUtc)) s,
      ],
      needsApproval: _approval(bookingId),
      note: _approval(bookingId)
          ? const LocalizedText(
              ar: 'يحتاج هذا التغيير موافقة المعلم. تبقى حصتك الأصلية كما هي حتى يوافق.',
              en: 'The teacher has to approve this. Your lesson stays as it is until then.',
            )
          : const LocalizedText(
              ar: 'يتم التغيير فورًا ولا يتأثر رصيدك.',
              en: 'The change happens at once and your credit is not touched.',
            ),
    ),
  );

  @override
  Future<RescheduleResult> reschedule({
    required String bookingId,
    required DateTime newStartUtc,
    required String idempotencyKey,
  }) => scenario.run(() {
    final again = _rescheduleByKey[idempotencyKey];
    if (again != null) return again;
    if (takenSlots.contains(newStartUtc)) {
      throw const Failure('SLOT_TAKEN', code: 409, kind: FailureKind.conflict);
    }
    final RescheduleResult result;
    if (_approval(bookingId)) {
      final request = RescheduleRequest(
        id: 'rq${++_n}',
        status: RescheduleRequestStatus.pending,
        requestedStartUtc: newStartUtc,
      );
      changes.requests[bookingId] = request;
      result = RescheduleResult(request: request);
    } else {
      changes.moved[bookingId] = newStartUtc;
      result = RescheduleResult(newStartUtc: newStartUtc);
    }
    return _rescheduleByKey[idempotencyKey] = result;
  });

  @override
  Future<MakeupOffer> getMakeupOffer(String offerId) => scenario.run(() {
    if (offerExpired) {
      throw const Failure(
        'OFFER_EXPIRED',
        code: 409,
        kind: FailureKind.conflict,
      );
    }
    return MakeupOffer(
      id: offerId,
      originalStartUtc: time.dayUtc(-8, 16),
      expiresAtUtc: time.dayUtc(5, 9),
      learnerZoneId: 'Asia/Riyadh',
      teacherZoneId: 'Africa/Cairo',
      slots: _slots(),
    );
  });

  @override
  Future<DateTime> acceptMakeup({
    required String offerId,
    required DateTime startUtc,
    required String idempotencyKey,
  }) => scenario.run(() {
    if (offerExpired) {
      throw const Failure(
        'OFFER_EXPIRED',
        code: 409,
        kind: FailureKind.conflict,
      );
    }
    if (takenSlots.contains(startUtc)) {
      throw const Failure('SLOT_TAKEN', code: 409, kind: FailureKind.conflict);
    }
    changes.keptOffers.add(offerId);
    return changes.bookedOffers[offerId] = startUtc;
  });

  @override
  Future<void> keepCredit({
    required String offerId,
    required String idempotencyKey,
  }) => scenario.run<void>(() => changes.keptOffers.add(offerId));

  @override
  Future<CreditsLeft> getCreditsLeft() => scenario.run(
    () => CreditsLeft(
      available: credits,
      nextRenewalUtc: time.dayUtc(21, 9),
      canTopUp: canTopUp,
      canChangePlan: canChangePlan,
    ),
    empty: () => const CreditsLeft(available: 0),
  );
}
