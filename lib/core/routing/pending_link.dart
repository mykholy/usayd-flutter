/// A link the app was opened with while nobody was signed in. The guardian's
/// invitation link needs a signed-in guardian, so the app asks them to sign
/// in and then brings them back to it (USYD-783). The link carries a secret
/// token: it is kept in memory only (never written to disk, a query string or
/// a log), and is cleared as soon as it is used or somebody signs out.
class PendingLink {
  String? location;
}
