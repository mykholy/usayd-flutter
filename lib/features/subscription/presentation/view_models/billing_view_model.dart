import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/billing_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/invoice_opener.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/billing_repository.dart';

/// What happened when the learner opened an invoice or a receipt.
enum InvoiceOpenResult { opened, unavailable }

/// USYD-779 · “My subscription”: the status card, the credit wallet, the
/// payments and the invoices. Everything is read-only, and every judgment
/// (the state, “expiring soon”, refund eligibility) is the server's.
///
/// The last good [BillingSnapshot] lives in this object only: it dies with
/// the screen, so no money data is written to disk or kept across accounts.
/// A failed refresh keeps it, and the state view shows it as read-only
/// “offline” (USYD-74: persistent, account-scoped storage is still open).
class BillingViewModel {
  BillingViewModel({
    required BillingRepository repository,
    required Clock clock,
    required InvoiceOpener opener,
    this.learnerId,
  }) : _repository = repository,
       _clock = clock,
       _opener = opener;

  final BillingRepository _repository;
  final Clock _clock;
  final InvoiceOpener _opener;

  /// Whose subscription this is: a guardian's child, or null for one's own.
  final String? learnerId;
  bool _isDisposed = false;

  final GenericCubit<BillingSnapshot?> snapshot = GenericCubit(null);

  /// The invoice whose link is being fetched: stops a double tap and lets
  /// the row show progress.
  final GenericCubit<String?> opening = GenericCubit(null);

  /// Loads the four reads one after another. The screen shows one view, so a
  /// failure in any read is a failure of the view (nothing half-shown).
  Future<void> load() async {
    snapshot.onLoadingState();
    try {
      final summary = await _repository.getSummary(learnerId: learnerId);
      final wallet = await _repository.getWallet(learnerId: learnerId);
      final payments = await _repository.getPayments(learnerId: learnerId);
      final invoices = await _repository.getInvoices(learnerId: learnerId);
      if (_isDisposed) return;
      snapshot.onUpdateData(
        BillingSnapshot(
          summary: summary,
          wallet: wallet,
          payments: payments,
          invoices: invoices,
          fetchedAtUtc: _clock.nowUtc(),
        ),
      );
    } on Failure catch (f) {
      if (_isDisposed) return;
      snapshot.onErrorState(f);
    }
  }

  /// Asks for a fresh signed link, then opens it outside the app. The link
  /// is never stored.
  Future<InvoiceOpenResult> openInvoice(String id) async {
    if (opening.state.data != null) return InvoiceOpenResult.unavailable;
    opening.onUpdateData(id);
    try {
      final link = await _repository.getInvoiceLink(id);
      final ok = await _opener.open(link);
      return ok ? InvoiceOpenResult.opened : InvoiceOpenResult.unavailable;
    } on Failure {
      return InvoiceOpenResult.unavailable;
    } finally {
      if (!_isDisposed) opening.onUpdateData(null);
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    snapshot.close();
    opening.close();
  }
}
