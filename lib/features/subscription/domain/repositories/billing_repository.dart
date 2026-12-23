import '../../../../core/contracts/api_contract.dart';
import '../entities/billing_entities.dart';

/// Data port for “My subscription” (USYD-779). Reads only. Throws `Failure`.
///
/// The status and the payments come from the checkout and payment reads that
/// already exist in the backend plan (USYD-366, 368, 480). The wallet and the
/// invoices have no learner read yet, so they are PROPOSED (USYD-771 G6, G7);
/// production binds a data source that reports `NOT_INTEGRATED`.
abstract interface class BillingRepository {
  /// The status card. The server names the state.
  @ProposedApi('USYD-771', 'get__v1_me_subscription')
  Future<SubscriptionSummary> getSummary();

  /// Credit balances and the history with each reason (G6).
  @ProposedApi('USYD-771', 'get__v1_me_credits')
  Future<CreditWallet> getWallet();

  /// The learner's payments, newest first (USYD-366, 368).
  @ProposedApi('USYD-771', 'get__v1_me_payments')
  Future<List<PaymentRecord>> getPayments();

  /// The learner's invoices and receipts, newest first (G7).
  @ProposedApi('USYD-771', 'get__v1_me_invoices')
  Future<List<InvoiceRecord>> getInvoices();

  /// A fresh signed link to one PDF (G7). Short-lived: ask when opening, never
  /// keep it.
  @ProposedApi('USYD-771', 'get__v1_me_invoices_id_link')
  Future<Uri> getInvoiceLink(String invoiceId);
}
