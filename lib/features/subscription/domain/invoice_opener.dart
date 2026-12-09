/// Opens an invoice or receipt PDF outside the app (the system viewer, which
/// has its own share action). Nothing is downloaded into the app.
abstract interface class InvoiceOpener {
  /// False when [link] is not `https` or nothing could open it.
  Future<bool> open(Uri link);
}
