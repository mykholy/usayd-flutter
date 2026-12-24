import '../../../../core/contracts/api_contract.dart';
import 'billing_entities.dart';
import 'learner_ref.dart';
import 'schedule_entities.dart';
import 'subscription_entities.dart';

/// Who completes a renewal payment. The server decides (USYD-780).
enum RenewalCharge {
  /// Charged by the server with a saved method; the result arrives by push.
  server,

  /// Needs the learner: no saved method, or the bank asks for a check.
  learner,
}

/// What the learner answers to a price change before a renewal.
enum PriceAnswer { accept, turnOff }

/// A renewal at a new price (UX-GLOB-007). There is no renewal at a new
/// price without the learner's answer.
class PriceChange {
  const PriceChange({
    required this.id,
    required this.oldPrice,
    required this.newPrice,
    required this.effectiveUtc,
    this.reason,
    this.canChangePlan = false,
  });

  final String id;
  final Money oldPrice;
  final Money newPrice;
  final DateTime effectiveUtc;

  /// Why, only if the server sends one.
  final LocalizedText? reason;

  /// Whether the server lets the learner pick another plan (D5).
  final bool canChangePlan;
}

/// A plan that can be bought again with the teacher and weekly pattern the
/// learner had. The server says whether those times are still free.
class ResubscribeOffer {
  const ResubscribeOffer({
    required this.selection,
    required this.teacherId,
    required this.teacherName,
    this.pattern,
    this.learnerZoneId,
    this.patternFree = false,
    this.learner,
  });

  /// The guardian's child the offer is for (G10); null for the learner.
  final LearnerRef? learner;

  final SubscribeSelection selection;
  final String teacherId;
  final String teacherName;
  final WeeklyPattern? pattern;
  final String? learnerZoneId;
  final bool patternFree;
}

/// The renewal side of “My subscription”: every field is the server's. The
/// app never works out a date or a state from another one.
class RenewalState {
  const RenewalState({
    required this.subscriptionId,
    this.autoRenew = false,
    this.canToggle = false,
    this.charge,
    this.priceChange,
    this.graceEndsUtc,
    this.creditsExpireUtc,
    this.resubscribe,
  });

  final String subscriptionId;
  final bool autoRenew;

  /// Whether the learner may switch auto-renew (not while past due, ended…).
  final bool canToggle;
  final RenewalCharge? charge;

  /// An unanswered price change, if any.
  final PriceChange? priceChange;

  /// The end of the grace period while past due (D8).
  final DateTime? graceEndsUtc;

  /// When unused credits expire (D12, O-02).
  final DateTime? creditsExpireUtc;
  final ResubscribeOffer? resubscribe;
}

/// What switching auto-renew would do, to be read and confirmed. Turning it
/// off explains the end of the term; turning it on needs consent again at the
/// current price. The text and the price are the server's.
class AutoRenewPreview {
  const AutoRenewPreview({
    required this.id,
    required this.enable,
    required this.explain,
    this.price,
  });

  final String id;
  final bool enable;
  final LocalizedText explain;

  /// The current price the learner consents to (turning on).
  final Money? price;
}

/// A new quote for a renewal the learner has to complete. Paying it is the
/// pay step (USYD-777).
class RenewalQuote {
  const RenewalQuote({
    required this.id,
    required this.total,
    required this.validUntilUtc,
  });

  final String id;
  final Money total;
  final DateTime validUntilUtc;
}
