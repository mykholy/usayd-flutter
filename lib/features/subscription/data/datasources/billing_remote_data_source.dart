import '../../../../core/common/models/failure.dart';
import '../../domain/entities/billing_entities.dart';

/// Remote data source for BillingRepository (PROPOSED API, USYD-771).
abstract interface class BillingRemoteDataSource {
  Future<SubscriptionSummary> getSummary({String? learnerId});

  Future<CreditWallet> getWallet({String? learnerId});

  Future<List<PaymentRecord>> getPayments({String? learnerId});

  Future<List<InvoiceRecord>> getInvoices({String? learnerId});

  Future<Uri> getInvoiceLink(String invoiceId);
}

/// Production binding until the endpoints are approved: every call fails with
/// `NOT_INTEGRATED` (no fabricated data).
class PendingBillingRemoteDataSource implements BillingRemoteDataSource {
  const PendingBillingRemoteDataSource();

  @override
  Future<SubscriptionSummary> getSummary({String? learnerId}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<CreditWallet> getWallet({String? learnerId}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<List<PaymentRecord>> getPayments({String? learnerId}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<List<InvoiceRecord>> getInvoices({String? learnerId}) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<Uri> getInvoiceLink(String invoiceId) =>
      Future.error(const Failure.notIntegrated());
}
