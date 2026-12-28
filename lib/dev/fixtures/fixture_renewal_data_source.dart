import '../../core/common/models/failure.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/subscription/data/datasources/renewal_remote_data_source.dart';
import '../../features/subscription/domain/entities/billing_entities.dart';
import '../../features/subscription/domain/entities/learner_ref.dart';
import '../../features/subscription/domain/entities/renewal_entities.dart';
import '../../features/subscription/domain/entities/schedule_entities.dart';
import '../../features/subscription/domain/entities/subscription_entities.dart';
import 'fixture_billing_data_source.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

Money _sar(int minor) => Money(minor, 'SAR');

/// SAMPLE renewal backend (dev flavor only). Not approved data (O-02, D5,
/// D7, D8, D10, D12 are undecided): dates, prices and who charges are made up
/// here, and follow the state of the sample billing server so the app never
/// has to decide any of them.
class FixtureRenewalDataSource implements RenewalRemoteDataSource {
  FixtureRenewalDataSource(this.scenario, this.time, this.billing);

  final FixtureScenario scenario;
  final FixtureTime time;
  final FixtureBillingDataSource billing;

  /// Auto-renew as the server holds it.
  bool autoRenew = true;

  /// The sample child's own switch.
  bool childAutoRenew = true;

  /// Tests: whom the child's resubscribe offer names.
  String offerLearnerId = FixtureBillingDataSource.child;

  /// Tests: whose auto-renew was previewed.
  final previewLearners = <String?>[];

  /// Who completes a renewal payment.
  RenewalCharge charge = RenewalCharge.server;

  /// Whether the server lets the learner pick another plan (D5).
  bool canChangePlan = true;

  /// Whether the times of the old pattern are still free.
  bool patternFree = true;

  /// Whether the price change was answered.
  bool priceChangeAnswered = false;

  /// Whether the child's own price change was answered.
  bool childPriceAnswered = false;

  /// Tests: the next write finds the price (or the text) has changed.
  bool changesOnConfirm = false;

  final _answers = <String, PriceAnswer>{};
  final _toggles = <String>{};
  var _version = 0;
  var _n = 0;

  int get _currentMinor => 34900 + 1000 * _version;

  bool get _live =>
      billing.status != BillingStatus.none &&
      billing.status != BillingStatus.pendingPayment;

  @override
  Future<RenewalState> getRenewal({String? learnerId}) =>
      scenario.run(() => learnerId == null ? _state() : _childState(learnerId));

  RenewalState _childState(String learnerId) {
    final s = billing.statusOf(learnerId);
    if (s == BillingStatus.none) {
      return const RenewalState(subscriptionId: '', autoRenew: false);
    }
    final ended = s == BillingStatus.cancelled || s == BillingStatus.expired;
    return RenewalState(
      subscriptionId: 'sub-$learnerId',
      autoRenew: !ended && childAutoRenew,
      canToggle: !ended,
      charge: ended ? null : charge,
      priceChange: s == BillingStatus.renewalDueSoon && !childPriceAnswered
          ? PriceChange(
              id: 'pc-$learnerId',
              oldPrice: _sar(19900),
              newPrice: _sar(21900 + 1000 * _version),
              effectiveUtc: time.dayUtc(3, 9),
              canChangePlan: false,
            )
          : null,
      resubscribe: ended && billing.canResubscribe
          ? ResubscribeOffer(
              selection: const SubscribeSelection(
                planId: 'plan-essential',
                term: PlanTerm.monthly,
              ),
              teacherId: 'teacher-1',
              teacherName: 'Ustadh Khalid',
              learner: LearnerRef(id: offerLearnerId, name: 'Omar'),
            )
          : null,
    );
  }

  RenewalState _state() {
    final s = billing.status;
    final ended = s == BillingStatus.cancelled || s == BillingStatus.expired;
    return RenewalState(
      subscriptionId: _live ? 'sub-1' : '',
      autoRenew: _live && !ended && autoRenew,
      canToggle: s == BillingStatus.active || s == BillingStatus.renewalDueSoon,
      charge: s == BillingStatus.pastDue
          ? RenewalCharge.learner
          : _live && !ended
          ? charge
          : null,
      priceChange: s == BillingStatus.renewalDueSoon && !priceChangeAnswered
          ? PriceChange(
              // The id stays; the price moves: the app must not reuse the old key.
              id: 'pc-1',
              oldPrice: _sar(34900),
              newPrice: _sar(37900 + 1000 * _version),
              effectiveUtc: time.dayUtc(3, 9),
              reason: const LocalizedText(
                ar: 'تحديث قائمة الأسعار.',
                en: 'The price list was updated.',
              ),
              canChangePlan: canChangePlan,
            )
          : null,
      graceEndsUtc: s == BillingStatus.pastDue ? time.dayUtc(4, 9) : null,
      creditsExpireUtc: s == BillingStatus.pastDue || s == BillingStatus.expired
          ? time.dayUtc(s == BillingStatus.expired ? 20 : 9, 9)
          : null,
      resubscribe: ended && billing.canResubscribe
          ? ResubscribeOffer(
              selection: const SubscribeSelection(
                planId: 'plan-steady',
                term: PlanTerm.monthly,
              ),
              teacherId: 'teacher-1',
              teacherName: 'Ustadh Khalid',
              learnerZoneId: 'Asia/Riyadh',
              patternFree: patternFree,
              pattern: WeeklyPattern(
                slots: const [
                  WeeklySlot(weekday: DateTime.sunday, minuteOfDay: 19 * 60),
                  WeeklySlot(weekday: DateTime.tuesday, minuteOfDay: 19 * 60),
                ],
                startDay: time.dayUtc(1, 0),
              ),
            )
          : null,
    );
  }

  @override
  Future<AutoRenewPreview> previewAutoRenew({
    required bool enable,
    String? learnerId,
  }) => scenario.run(() {
    previewLearners.add(learnerId);
    return AutoRenewPreview(
      id: 'rp-${enable ? 'on' : 'off'}',
      enable: enable,
      price: enable ? _sar(_currentMinor) : null,
      explain: enable
          ? const LocalizedText(
              ar: 'سيتجدد اشتراكك تلقائيًا بالسعر الحالي في نهاية المدة.',
              en: 'Your plan will renew by itself at the current price at the end of the term.',
            )
          : const LocalizedText(
              ar: 'يستمر اشتراكك حتى نهاية المدة ثم يتوقف. تبقى الحصص المحجوزة بعد ذلك والرصيد غير المستخدم وفق السياسة.',
              en: 'Your plan runs to the end of the term, then stops. Lessons after that date and unused credits follow the policy.',
            ),
    );
  });

  void _maybeChange(String code) {
    if (!changesOnConfirm) return;
    changesOnConfirm = false;
    _version++;
    throw Failure(code, code: 409, kind: FailureKind.conflict);
  }

  @override
  Future<void> setAutoRenew({
    required String subscriptionId,
    required String previewId,
    required bool enable,
    required String idempotencyKey,
  }) => scenario.run<void>(() {
    if (_toggles.contains(idempotencyKey)) return;
    _maybeChange('PREVIEW_CHANGED');
    if (subscriptionId == 'sub-${FixtureBillingDataSource.child}') {
      childAutoRenew = enable;
    } else {
      autoRenew = enable;
    }
    _toggles.add(idempotencyKey);
  });

  @override
  Future<void> answerPriceChange({
    required String noticeId,
    required PriceAnswer answer,
    required String idempotencyKey,
  }) => scenario.run<void>(() {
    if (_answers.containsKey(idempotencyKey)) return;
    if (answer == PriceAnswer.accept) _maybeChange('PRICE_CHANGED');
    final off = answer == PriceAnswer.turnOff;
    if (noticeId == 'pc-${FixtureBillingDataSource.child}') {
      if (off) childAutoRenew = false;
      childPriceAnswered = true;
    } else {
      if (off) autoRenew = false;
      priceChangeAnswered = true;
    }
    _answers[idempotencyKey] = answer;
  });

  @override
  Future<RenewalQuote> getRenewalQuote({String? learnerId}) => scenario.run(
    () => RenewalQuote(
      id: 'rq-${++_n}',
      total: _sar(
        learnerId != null
            ? 19900
            : billing.status == BillingStatus.pastDue
            ? 34900
            : 37900,
      ),
      validUntilUtc: time.clock.nowUtc().add(const Duration(minutes: 15)),
    ),
  );
}
