import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/billing_entities.dart';
import '../../domain/repositories/billing_repository.dart';
import '../datasources/billing_remote_data_source.dart';

/// BillingRepository backed by [BillingRemoteDataSource].
class BillingRepositoryImpl implements BillingRepository {
  const BillingRepositoryImpl(this._remote);

  final BillingRemoteDataSource _remote;

  @override
  Future<SubscriptionSummary> getSummary() => guardFailure(_remote.getSummary);

  @override
  Future<CreditWallet> getWallet() => guardFailure(_remote.getWallet);

  @override
  Future<List<PaymentRecord>> getPayments() =>
      guardFailure(_remote.getPayments);

  @override
  Future<List<InvoiceRecord>> getInvoices() =>
      guardFailure(_remote.getInvoices);

  @override
  Future<Uri> getInvoiceLink(String invoiceId) =>
      guardFailure(() => _remote.getInvoiceLink(invoiceId));
}
