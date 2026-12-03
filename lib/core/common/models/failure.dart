/// What went wrong, independent of transport. The UI maps each kind to the
/// designed state (error / denied / offline / conflict / cooldown).
enum FailureKind {
  /// 5xx, malformed payload or unexpected error.
  server,

  /// No connection; the request never reached the server.
  offline,

  /// 403 — outside role or scope. Copy never reveals that a record exists.
  forbidden,

  /// 401 — session expired or invalid.
  unauthenticated,

  /// 422 — field errors in [Failure.fields].
  validation,

  /// 409 / 412 — version conflict; server copy in [Failure.fields].
  conflict,

  /// 429 — retry after [Failure.retryAfter].
  rateLimited,

  /// No approved API binding in this build.
  notIntegrated,
}

/// Failure carried by `GenericErrorState.responseError`.
///
/// [errorMessage] is a stable machine code (e.g. `SERVER_ERROR`), not
/// translated text: gen-l10n needs a BuildContext, so the UI translates.
class Failure implements Exception {
  const Failure(
    this.errorMessage, {
    this.code = 0,
    this.kind = FailureKind.server,
    this.fields = const {},
    this.retryAfter,
  });

  const Failure.offline()
    : errorMessage = 'OFFLINE',
      code = 0,
      kind = FailureKind.offline,
      fields = const {},
      retryAfter = null;

  const Failure.forbidden([this.errorMessage = 'FORBIDDEN'])
    : code = 403,
      kind = FailureKind.forbidden,
      fields = const {},
      retryAfter = null;

  const Failure.notIntegrated()
    : errorMessage = 'NOT_INTEGRATED',
      code = 0,
      kind = FailureKind.notIntegrated,
      fields = const {},
      retryAfter = null;

  /// Machine code shown as “Error code: …”.
  final String errorMessage;

  /// HTTP status, 0 when not applicable.
  final int code;
  final FailureKind kind;

  /// Field errors (422) or the server copy of a conflicting record (409/412).
  final Map<String, String> fields;
  final Duration? retryAfter;

  @override
  bool operator ==(Object other) =>
      other is Failure &&
      other.errorMessage == errorMessage &&
      other.code == code &&
      other.kind == kind;

  @override
  int get hashCode => Object.hash(errorMessage, code, kind);

  @override
  String toString() => 'Failure($kind, $errorMessage, $code)';
}
