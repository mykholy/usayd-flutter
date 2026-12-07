import '../../core/contracts/api_contract.dart';
import '../../features/subscription/data/datasources/subscription_remote_data_source.dart';
import '../../features/subscription/domain/entities/subscription_entities.dart';
import 'fixture_scenario.dart';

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
  FixtureSubscriptionDataSource(this.scenario);

  final FixtureScenario scenario;

  @override
  Future<PlanCatalog> getCatalog() => scenario.run(
    () => PlanCatalog(plans: _samplePlans),
    empty: () => PlanCatalog(plans: _samplePlans, countryServed: false),
  );

  @override
  Future<void> joinWaitlist({String? planId}) =>
      scenario.run<void>(() {}, empty: () {});
}
