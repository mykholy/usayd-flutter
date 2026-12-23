import 'package:url_launcher/url_launcher.dart';

import '../domain/invoice_opener.dart';

/// The system viewer or the browser, outside the app. Only `https` links
/// open: a signed link on any other scheme is refused.
class UrlInvoiceOpener implements InvoiceOpener {
  const UrlInvoiceOpener();

  @override
  Future<bool> open(Uri link) async {
    if (link.scheme != 'https' || link.host.isEmpty) return false;
    try {
      return await launchUrl(link, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
