/// Which links may bring the learner back from the pay page. Anything else is
/// ignored. The payment id is only used to ask the server.
///
/// The host and path are the web repo's to publish with the association
/// files (USYD-771 G3), so production allows no host yet.
class PaymentReturnPolicy {
  const PaymentReturnPolicy({this.hosts = const {}});

  /// PROPOSED (USYD-771 G3).
  static const path = '/pay/return';

  final Set<String> hosts;

  static final _id = RegExp(r'^[A-Za-z0-9_-]{1,64}$');

  /// The payment id, or null when [link] is not an allowed return link.
  String? paymentIdIn(Uri link) {
    if (link.scheme != 'https' || !hosts.contains(link.host)) return null;
    if (link.path != path || link.userInfo.isNotEmpty) return null;
    final ids = link.queryParametersAll['payment'];
    if (ids == null || ids.length != 1) return null;
    return _id.hasMatch(ids.single) ? ids.single : null;
  }
}
