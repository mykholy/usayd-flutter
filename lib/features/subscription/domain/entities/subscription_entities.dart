import '../../../../core/contracts/api_contract.dart';

/// How long one payment covers.
enum PlanTerm { monthly, quarterly, annual }

/// What one term of a plan costs, from the market's approved price book:
/// integer minor units + ISO 4217 code + exponent. The app never computes a
/// price, a saving or a tax (USYD-772): it shows what the server sends.
class PlanTermPrice {
  const PlanTermPrice({
    required this.term,
    required this.amountMinor,
    required this.currency,
    required this.perLessonMinor,
    this.exponent = 2,
    this.savingMinor,
    this.vatIncluded = false,
  });

  final PlanTerm term;
  final int amountMinor;
  final String currency;
  final int exponent;

  /// Price of one lesson on this term, sent by the server.
  final int perLessonMinor;

  /// Shown only when the server sends one.
  final int? savingMinor;

  /// True when VAT is part of [amountMinor].
  final bool vatIncluded;
}

/// A subscription plan (USYD-773). SAMPLE data only until the contract is
/// approved (USYD-771).
class SubscriptionPlan {
  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.lessonsPerMonth,
    required this.minutesPerLesson,
    required this.terms,
    this.isCurrent = false,
    this.renewalNote,
    this.policy,
  });

  final String id;
  final LocalizedText name;
  final int lessonsPerMonth;
  final int minutesPerLesson;
  final List<PlanTermPrice> terms;

  /// The learner's active plan (“Your plan”).
  final bool isCurrent;

  /// What renewal means for this plan, from the server.
  final LocalizedText? renewalNote;

  /// Cancellation and refund policy text, from the server.
  final LocalizedText? policy;

  PlanTermPrice? termPrice(PlanTerm term) {
    for (final t in terms) {
      if (t.term == term) return t;
    }
    return null;
  }
}

/// The plans on offer in the learner's market.
class PlanCatalog {
  const PlanCatalog({required this.plans, this.countryServed = true});

  final List<SubscriptionPlan> plans;

  /// False when the learner's country has no price book yet (waitlist).
  final bool countryServed;

  SubscriptionPlan? byId(String id) {
    for (final p in plans) {
      if (p.id == id) return p;
    }
    return null;
  }
}

/// What replaces the prices and the Subscribe button on the plan sheet.
enum PlanAvailability {
  /// `checkout_v1` is off (production today): “Available soon · Notify me”.
  soon,

  /// The country has no price book: “Not available yet” and the waitlist.
  countryNotServed,

  /// Kids profile or a minor: no price, “Ask your guardian”.
  guardian,

  /// Sign in first, then back to the same plan and term.
  signedOut,

  /// Prices and Subscribe are shown.
  ready,
}

/// The plan and term the learner chose; the next steps (teacher, schedule,
/// hold, pay) read it.
class SubscribeSelection {
  const SubscribeSelection({
    required this.planId,
    required this.term,
    this.planName,
  });

  final String planId;

  /// The name the learner saw when choosing. Null for an offer that carries
  /// none: screens then show the term alone, never the id.
  final LocalizedText? planName;
  final PlanTerm term;
}
