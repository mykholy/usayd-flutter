import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/renewal_entities.dart';
import '../../domain/repositories/renewal_repository.dart';
import '../datasources/renewal_remote_data_source.dart';

/// RenewalRepository backed by [RenewalRemoteDataSource].
class RenewalRepositoryImpl implements RenewalRepository {
  const RenewalRepositoryImpl(this._remote);

  final RenewalRemoteDataSource _remote;

  @override
  Future<RenewalState> getRenewal({String? learnerId}) =>
      guardFailure(() => _remote.getRenewal(learnerId: learnerId));

  @override
  Future<AutoRenewPreview> previewAutoRenew({
    required bool enable,
    String? learnerId,
  }) => guardFailure(
    () => _remote.previewAutoRenew(enable: enable, learnerId: learnerId),
  );

  @override
  Future<void> setAutoRenew({
    required String subscriptionId,
    required String previewId,
    required bool enable,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.setAutoRenew(
      subscriptionId: subscriptionId,
      previewId: previewId,
      enable: enable,
      idempotencyKey: idempotencyKey,
    ),
  );

  @override
  Future<void> answerPriceChange({
    required String noticeId,
    required PriceAnswer answer,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.answerPriceChange(
      noticeId: noticeId,
      answer: answer,
      idempotencyKey: idempotencyKey,
    ),
  );

  @override
  Future<RenewalQuote> getRenewalQuote({String? learnerId}) =>
      guardFailure(() => _remote.getRenewalQuote(learnerId: learnerId));
}
