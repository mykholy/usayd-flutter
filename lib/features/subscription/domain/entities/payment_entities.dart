import '../../../../core/contracts/api_contract.dart';

/// What the server says about a payment. Only [succeeded] is success: a
/// value the app does not know is read as [pending].
enum PaymentStatus { succeeded, pending, failed, cancelled }

/// A payment the server started: where the learner pays.
class CheckoutSession {
  const CheckoutSession({required this.paymentId, required this.payUrl});

  final String paymentId;

  /// The provider's hosted page. The app holds no card data or keys.
  final Uri payUrl;
}

class PaymentState {
  const PaymentState({
    required this.paymentId,
    required this.status,
    this.reason,
  });

  final String paymentId;
  final PaymentStatus status;

  /// The server's words for a decline.
  final LocalizedText? reason;
}

/// A payment that was started and has no final answer yet. Kept on the
/// device so that a retry or a restart never pays twice.
class PendingPayment {
  const PendingPayment({
    required this.accountId,
    required this.quoteId,
    required this.idempotencyKey,
    this.paymentId,
  });

  final String accountId;
  final String quoteId;
  final String idempotencyKey;

  /// Null while the server has not answered the start call.
  final String? paymentId;

  PendingPayment withPayment(String id) => PendingPayment(
    accountId: accountId,
    quoteId: quoteId,
    idempotencyKey: idempotencyKey,
    paymentId: id,
  );
}
