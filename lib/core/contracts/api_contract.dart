/// Binds a repository method to an operationId in `07_api/openapi.yaml`.
class OperationId {
  const OperationId(this.id);

  final String id;
}

/// Marks a method that targets a PROPOSED operation
/// (`07_api/openapi.proposed.yaml`). Not approved: callers must stay behind
/// the `proposed_api_v1` flag and fail safe when it is off.
class ProposedApi {
  const ProposedApi(this.proposalId, this.operationId);

  /// Reconciliation id, e.g. `P-35`.
  final String proposalId;
  final String operationId;
}

/// Marks data the screen shows but no approved schema provides yet.
/// Production repositories return nothing for it; the UI stays safe.
class ApiGap {
  const ApiGap(this.note);

  final String note;
}

/// Bilingual text for content whose language is decided by the source
/// (catalogue names, teacher notes, sample data). Not UI copy — that lives
/// in the ARB files.
class LocalizedText {
  const LocalizedText({required this.ar, required this.en});

  final String ar;
  final String en;

  String of(String languageCode) => languageCode == 'ar' ? ar : en;
}
