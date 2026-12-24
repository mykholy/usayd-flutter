import '../../../../core/contracts/api_contract.dart';
import '../entities/renewal_entities.dart';

/// Data port for renewal (USYD-780). [learnerId] on a read is the guardian's child (G10); null is the signed-in
/// learner. Writes are bound to a subscription, notice, preview or payment
/// id. Throws `Failure`.
///
/// Auto-renew consent is `setRenewalConsent` (USYD-480, proposed). The rest
/// has no operation yet and is PROPOSED (USYD-771 G12, G13); production binds
/// a data source that reports `NOT_INTEGRATED`. Conflict codes arrive in
/// `Failure.errorMessage`: `PREVIEW_CHANGED`, `PRICE_CHANGED`.
abstract interface class RenewalRepository {
  /// Auto-renew, the price change, the grace period and the expiry (G12).
  @ProposedApi('USYD-771', 'get__v1_me_renewal')
  Future<RenewalState> getRenewal({String? learnerId});

  /// What switching auto-renew would do, before the learner confirms.
  @ProposedApi('USYD-780', 'post__v1_me_renewal_preview')
  Future<AutoRenewPreview> previewAutoRenew({
    required bool enable,
    String? learnerId,
  });

  /// Records the learner's answer to [preview] (USYD-480).
  @ProposedApi('USYD-480', 'setRenewalConsent')
  Future<void> setAutoRenew({
    required String subscriptionId,
    required String previewId,
    required bool enable,
    required String idempotencyKey,
  });

  /// Answers a price change: accept it (new consent) or turn renewal off.
  @ProposedApi('USYD-780', 'post__v1_me_price_changes_id_answer')
  Future<void> answerPriceChange({
    required String noticeId,
    required PriceAnswer answer,
    required String idempotencyKey,
  });

  /// A new quote for “Renew now” / “Pay now” (USYD-411).
  @ProposedApi('USYD-411', 'post__api_v1_me_checkout_quotes')
  Future<RenewalQuote> getRenewalQuote({String? learnerId});
}
