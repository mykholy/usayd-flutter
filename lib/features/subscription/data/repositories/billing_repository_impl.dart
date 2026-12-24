import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/billing_entities.dart';
import '../../domain/repositories/billing_repository.dart';
import '../datasources/billing_remote_data_source.dart';

/// BillingRepository backed by [BillingRemoteDataSource].
class BillingRepositoryImpl implements BillingRepository {
  const BillingRepositoryImpl(this._remote);

  final BillingRemoteDataSource _remote;

  @override
  Future<SubscriptionSummary> getSummary({String? learnerId}) =>
      guardFailure(() => _remote.getSummary(learnerId: learnerId));

  @override
  Future<CreditWallet> getWallet({String? learnerId}) =>
      guardFailure(() => _remote.getWallet(learnerId: learnerId));

  @override
  Future<List<PaymentRecord>> getPayments({String? learnerId}) =>
      guardFailure(() => _remote.getPayments(learnerId: learnerId));

  @override
  Future<List<InvoiceRecord>> getInvoices({String? learnerId}) =>
      guardFailure(() => _remote.getInvoices(learnerId: learnerId));

  @override
  Future<Uri> getInvoiceLink(String invoiceId) =>
      guardFailure(() => _remote.getInvoiceLink(invoiceId));
}
