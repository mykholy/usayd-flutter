import '../../../../core/common/models/failure.dart';
import '../../domain/entities/renewal_entities.dart';

/// Remote data source for RenewalRepository (PROPOSED API, USYD-771).
abstract interface class RenewalRemoteDataSource {
  Future<RenewalState> getRenewal({String? learnerId});

  Future<AutoRenewPreview> previewAutoRenew({
    required bool enable,
    String? learnerId,
  });

  Future<void> setAutoRenew({
    required String subscriptionId,
    required String previewId,
    required bool enable,
    required String idempotencyKey,
  });

  Future<void> answerPriceChange({
    required String noticeId,
    required PriceAnswer answer,
    required String idempotencyKey,
  });

  Future<RenewalQuote> getRenewalQuote({String? learnerId});
}

/// Production binding until the endpoints are approved: every call fails with
/// `NOT_INTEGRATED` (no fabricated data).
class PendingRenewalRemoteDataSource implements RenewalRemoteDataSource {
  const PendingRenewalRemoteDataSource();

  @override
  Future<RenewalState> getRenewal({String? learnerId}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<AutoRenewPreview> previewAutoRenew({
    required bool enable,
    String? learnerId,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<void> setAutoRenew({
    required String subscriptionId,
    required String previewId,
    required bool enable,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<void> answerPriceChange({
    required String noticeId,
    required PriceAnswer answer,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<RenewalQuote> getRenewalQuote({String? learnerId}) =>
      Future.error(const Failure.notIntegrated());
}
