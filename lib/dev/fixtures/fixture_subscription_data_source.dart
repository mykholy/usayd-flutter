import '../../core/common/models/failure.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/subscription/data/datasources/subscription_remote_data_source.dart';
import '../../features/subscription/domain/entities/checkout_entities.dart';
import '../../features/subscription/domain/entities/schedule_entities.dart';
import '../../features/subscription/domain/entities/subscription_entities.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

const _renewal = LocalizedText(
  ar: 'تتجدد الباقة تلقائيًا في نهاية كل مدة، وتُخبَر قبل التجديد، ويمكنك الإلغاء قبله.',
  en: 'The plan renews at the end of each term. You are told before it does, and you can cancel before then.',
);
const _policy = LocalizedText(
  ar: 'يمكنك إلغاء التجديد في أي وقت. أحكام الاسترداد حسب السياسة المعتمدة.',
  en: 'You can stop renewal at any time. Refunds follow the approved policy.',
);

PlanTermPrice _t(PlanTerm term, int amount, int perLesson, {int? saving}) =>
    PlanTermPrice(
      term: term,
      amountMinor: amount,
      currency: 'SAR',
      perLessonMinor: perLesson,
      savingMinor: saving,
      vatIncluded: true,
    );

/// SAMPLE plans (dev flavor only). These are NOT approved prices (O-02):
/// the sample server computes them so the app never has to.
final _samplePlans = [
  SubscriptionPlan(
    id: 'plan-essential',
    name: const LocalizedText(ar: 'أساسي', en: 'Essential'),
    lessonsPerMonth: 4,
    minutesPerLesson: 30,
    terms: [
      _t(PlanTerm.monthly, 19900, 4975),
      _t(PlanTerm.quarterly, 56700, 4725, saving: 3000),
      _t(PlanTerm.annual, 214800, 4475, saving: 24000),
    ],
    renewalNote: _renewal,
    policy: _policy,
  ),
  SubscriptionPlan(
    id: 'plan-steady',
    name: const LocalizedText(ar: 'منتظم', en: 'Steady'),
    lessonsPerMonth: 8,
    minutesPerLesson: 30,
    terms: [
      _t(PlanTerm.monthly, 34900, 4363),
      _t(PlanTerm.quarterly, 99500, 4146, saving: 5200),
      _t(PlanTerm.annual, 376900, 3926, saving: 41900),
    ],
    isCurrent: true,
    renewalNote: _renewal,
    policy: _policy,
  ),
  SubscriptionPlan(
    id: 'plan-intensive',
    name: const LocalizedText(ar: 'مكثّف', en: 'Intensive'),
    lessonsPerMonth: 12,
    minutesPerLesson: 30,
    terms: [
      _t(PlanTerm.monthly, 47900, 3992),
      _t(PlanTerm.quarterly, 136500, 3792, saving: 7200),
      _t(PlanTerm.annual, 515000, 3576, saving: 59800),
    ],
    renewalNote: _renewal,
    policy: _policy,
  ),
];

/// SAMPLE subscription backend. The dev menu's “empty” state plays a country
/// with no price book, so the waitlist screen can be seen.
class FixtureSubscriptionDataSource implements SubscriptionRemoteDataSource {
  FixtureSubscriptionDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  /// Dev menu and tests: times somebody else took meanwhile, so the hold
  /// is partial (or fails when every time is taken).
  final takenStarts = <DateTime>{};

  /// Dev menu and tests: the next quote costs more than the last one.
  bool nextQuoteChanges = false;

  /// Idempotent retries: the same key gives back the same hold or quote.
  final _holdsByKey = <String, SeriesHold>{};

  /// How many different holds were asked for (tests).
  int get holdsMade => _holdsByKey.length;
  final _quotesByKey = <String, CheckoutQuote>{};
  final _plansByHold = <String, (String, PlanTerm)>{};
  var _counter = 0;

  /// SAMPLE hold length (10 minutes). The real length is the server's
  /// (USYD-770 D3, undecided).
  static const holdLength = Duration(minutes: 10);
  static const quoteLength = Duration(minutes: 15);

  @override
  Future<PlanCatalog> getCatalog() => scenario.run(
    () => PlanCatalog(plans: _samplePlans),
    empty: () => PlanCatalog(plans: _samplePlans, countryServed: false),
  );

  @override
  Future<void> joinWaitlist({String? planId}) =>
      scenario.run<void>(() {}, empty: () {});

  /// SAMPLE free times: every day 15:00–21:30 Riyadh (12:00–18:30 UTC) for
  /// 60 days; every third day 19:00 Riyadh is busy. The dev menu's “empty”
  /// state plays a teacher with no free time at all.
  @override
  Future<TeacherAvailability> getAvailability({
    required String teacherId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => scenario.run(
    () {
      final now = time.clock.nowUtc();
      final free = <DateTime>[];
      for (var d = 0; d < 60; d++) {
        for (var h = 12; h <= 18; h++) {
          for (final m in const [0, 30]) {
            final s = time.dayUtc(d, h).add(Duration(minutes: m));
            if (!s.isAfter(now) || s.isBefore(fromUtc)) continue;
            if (!s.isBefore(toUtc)) continue;
            if (d % 3 == 0 && h == 16 && m == 0) continue;
            free.add(s);
          }
        }
      }
      return TeacherAvailability(
        teacherId: teacherId,
        teacherZoneId: 'Africa/Cairo',
        learnerZoneId: 'Asia/Riyadh',
        freeSlots: free,
      );
    },
    empty: () => TeacherAvailability(
      teacherId: teacherId,
      teacherZoneId: 'Africa/Cairo',
      learnerZoneId: 'Asia/Riyadh',
      freeSlots: const [],
    ),
  );

  /// The sample server's consent check, and what it was asked (tests).
  bool Function(String learnerId)? canEnrol;
  final holdLearnerIds = <String?>[];

  @override
  Future<SeriesHold> holdSeries({
    required String planId,
    required PlanTerm term,
    required String teacherId,
    required List<DateTime> startsUtc,
    required String idempotencyKey,
    String? learnerId,
  }) => scenario.run(() {
    holdLearnerIds.add(learnerId);
    if (learnerId != null && !(canEnrol?.call(learnerId) ?? false)) {
      throw const Failure('CONSENT_REQUIRED', code: 403);
    }
    final again = _holdsByKey[idempotencyKey];
    if (again != null) return again;
    final taken = [
      for (final s in startsUtc)
        if (takenStarts.contains(s.toUtc())) s,
    ];
    if (taken.length == startsUtc.length) {
      throw const Failure('SLOT_TAKEN', code: 409);
    }
    final hold = SeriesHold(
      id: 'hold-${++_counter}',
      expiresAtUtc: time.clock.nowUtc().add(holdLength),
      held: [
        for (final s in startsUtc)
          if (!taken.contains(s)) s,
      ],
      taken: taken,
    );
    _plansByHold[hold.id] = (planId, term);
    return _holdsByKey[idempotencyKey] = hold;
  });

  @override
  Future<void> releaseHold(String holdId) => scenario.run<void>(() {
    _plansByHold.remove(holdId);
  });

  /// SAMPLE quote: the sample server does the money maths so the app never
  /// has to. VAT is included, 15/115 of the total.
  @override
  Future<CheckoutQuote> requestQuote({
    required String holdId,
    required String idempotencyKey,
  }) => scenario.run(() {
    final again = _quotesByKey[idempotencyKey];
    if (again != null) return again;
    final chosen = _plansByHold[holdId];
    if (chosen == null) throw const Failure('HOLD_EXPIRED', code: 410);
    final plan = _samplePlans.firstWhere((p) => p.id == chosen.$1);
    final price = plan.termPrice(chosen.$2)!;
    final raise = nextQuoteChanges ? 1000 : 0;
    nextQuoteChanges = false;
    final total = price.amountMinor + raise;
    final saving = price.savingMinor;
    return _quotesByKey[idempotencyKey] = CheckoutQuote(
      id: 'quote-${++_counter}',
      holdId: holdId,
      merchant: const LocalizedText(
        ar: 'أُسيد أكاديمي (عيّنة)',
        en: 'Usayd Academy (sample)',
      ),
      currency: price.currency,
      subtotalMinor: total + (saving ?? 0),
      discountMinor: saving,
      taxMinor: (total * 15 / 115).round(),
      totalMinor: total,
      expiresAtUtc: time.clock.nowUtc().add(quoteLength),
      renewalExplain: const LocalizedText(
        ar: 'تتجدد الباقة تلقائيًا في نهاية كل مدة بالسعر المعتمد حينها. تُخبَر قبل التجديد ويمكنك الإلغاء قبله.',
        en: 'The plan renews by itself at the end of each term at the price then approved. You are told before, and you can cancel before.',
      ),
      terms: const LocalizedText(
        ar: 'أوافق على شروط الاشتراك. (نص تجريبي)',
        en: 'I agree to the subscription terms. (sample text)',
      ),
      refundSummary: const LocalizedText(
        ar: 'يمكنك الإلغاء قبل أول درس. بعده تُطبَّق سياسة الاسترداد المعتمدة.',
        en: 'You can cancel before the first lesson. After it, the approved refund policy applies.',
      ),
    );
  });
}
