import '../../../../core/contracts/api_contract.dart';

/// What a user may ask for. Only a request: the policy that handles it is the
/// owner's.
enum DataRequestKind { export, deletion }

/// Data requests (USYD-760). No backend task has these operations yet.
abstract interface class PrivacyRepository {
  /// The requests already received and not yet handled.
  @ProposedApi('USYD-760', 'get__api_v1_me_data_requests')
  Future<Set<DataRequestKind>> pending();

  @ProposedApi('USYD-760', 'post__api_v1_me_data_requests')
  Future<void> request(DataRequestKind kind, {required String idempotencyKey});
}
