import 'package:url_launcher/url_launcher.dart';

import '../domain/payment_ports.dart';

/// The system browser sheet (SFSafariViewController or Custom Tabs), never a
/// WebView. Only `https` pages open.
class UrlPaymentHandoff implements PaymentHandoff {
  const UrlPaymentHandoff();

  @override
  Future<bool> open(Uri payUrl) async {
    if (payUrl.scheme != 'https' || payUrl.host.isEmpty) return false;
    try {
      return await launchUrl(payUrl, mode: LaunchMode.inAppBrowserView);
    } catch (_) {
      return false;
    }
  }
}
