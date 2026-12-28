import '../../core/common/models/failure.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/subscription/data/datasources/refund_remote_data_source.dart';
import '../../features/subscription/domain/entities/billing_entities.dart';
import '../../features/subscription/domain/entities/refund_entities.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

Money _sar(int minor) => Money(minor, 'SAR');

/// SAMPLE refund backend (dev flavor only). Not approved data (O-02, D1, D5,
/// O-04 are undecided): which payment is refundable, the amount, the
/// deduction and the timing are made up here and written, not computed. The
/// payment `p1` is eligible; `p2` is outside the window.
class FixtureRefundDataSource implements RefundRemoteDataSource {
  FixtureRefundDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  /// Tests: a child, so only the guardian asks.
  bool guardianOnly = false;

  /// Tests: the next confirm finds the preview has changed.
  bool changesOnConfirm = false;

  /// Tests: the server holds a request for `p1` before the app asks.
  RefundStatus? existing;

  final _byKey = <String, RefundRequest>{};
  final _made = <String, RefundRequest>{};
  var _version = 0;
  var _n = 0;

  /// What the server holds for a payment, set up by a test or made by a
  /// confirm.
  RefundRequest? _requestFor(String paymentId) {
    final made = _made[paymentId];
    if (made != null) return made;
    final seeded = existing;
    if (seeded == null || paymentId != 'p1') return null;
    return RefundRequest(
      id: 'rr-seed',
      paymentId: 'p1',
      status: seeded,
      requestedUtc: time.dayUtc(-2, 9),
      amount: _sar(29900),
      rejectionReason: seeded == RefundStatus.rejected
          ? const LocalizedText(
              ar: 'الحصص المستخدمة تتجاوز الحد.',
              en: 'The lessons used are over the limit.',
            )
          : null,
      paidOutUtc: seeded == RefundStatus.paidOut ? time.dayUtc(-1, 9) : null,
      methodLabel: seeded == RefundStatus.paidOut
          ? const LocalizedText(ar: 'بطاقة مدى', en: 'Mada card')
          : null,
    );
  }

  /// Tests: whose refunds were read.
  final readLearners = <String?>[];

  @override
  Future<List<RefundRequest>> getRefunds({String? learnerId}) =>
      scenario.run(() {
        readLearners.add(learnerId);
        return [
          for (final id
              in learnerId == null ? const ['p1', 'p2'] : ['$learnerId-p1'])
            ?_requestFor(id),
        ];
      }, empty: () => const []);

  @override
  Future<RefundForm> getRefundForm(String paymentId) => scenario.run(
    () => paymentId == 'p1' || paymentId == 'c1-p1'
        ? RefundForm(
            paymentId: paymentId,
            eligible: true,
            guardianOnly: guardianOnly,
            reasons: const [
              RefundReason(
                id: 'plan',
                label: LocalizedText(
                  ar: 'الباقة لا تناسبني',
                  en: 'The plan does not suit me',
                ),
              ),
              RefundReason(
                id: 'teacher',
                label: LocalizedText(
                  ar: 'لم أجد المعلّم المناسب',
                  en: 'I did not find the right teacher',
                ),
              ),
              RefundReason(
                id: 'other',
                label: LocalizedText(ar: 'سبب آخر', en: 'Another reason'),
              ),
            ],
          )
        : RefundForm(
            paymentId: paymentId,
            eligible: false,
            guardianOnly: guardianOnly,
            notEligibleReason: const LocalizedText(
              ar: 'انتهت مدة طلب الاسترداد لهذه الدفعة.',
              en: 'The refund window for this payment has ended.',
            ),
          ),
  );

  @override
  Future<RefundPreview> previewRefund({
    required String paymentId,
    required String reasonId,
    String? note,
  }) => scenario.run(
    () => RefundPreview(
      // The id stays; the amount moves: the app must not reuse the old key.
      id: 'rf-1',
      amount: _sar(29900 - 1000 * _version),
      deduction: _sar(5000 + 1000 * _version),
      deductionNote: const LocalizedText(
        ar: 'تكلفة الحصص التي حضرتها.',
        en: 'The cost of the lessons you attended.',
      ),
      creditsNote: const LocalizedText(
        ar: 'يُلغى الرصيد المتبقي.',
        en: 'The credits that are left are cancelled.',
      ),
      lessonsNote: const LocalizedText(
        ar: 'تُلغى الحصص المحجوزة بعد اليوم.',
        en: 'Lessons booked from today on are cancelled.',
      ),
      duration: const LocalizedText(
        ar: 'من ٣ إلى ٥ أيام عمل.',
        en: '3 to 5 working days.',
      ),
    ),
  );

  @override
  Future<RefundRequest> requestRefund({
    required String paymentId,
    required String previewId,
    required String reasonId,
    required String idempotencyKey,
    String? note,
  }) => scenario.run(() {
    final first = _byKey[idempotencyKey];
    if (first != null) return first;
    if (_requestFor(paymentId)?.isOpen ?? false) {
      throw const Failure(
        'ALREADY_REQUESTED',
        code: 409,
        kind: FailureKind.conflict,
      );
    }
    if (changesOnConfirm) {
      changesOnConfirm = false;
      _version++;
      throw const Failure(
        'PREVIEW_CHANGED',
        code: 409,
        kind: FailureKind.conflict,
      );
    }
    final made = RefundRequest(
      id: 'rr-${++_n}',
      paymentId: paymentId,
      status: RefundStatus.requested,
      requestedUtc: time.clock.nowUtc(),
      amount: _sar(29900 - 1000 * _version),
    );
    _made[paymentId] = made;
    return _byKey[idempotencyKey] = made;
  });
}
