import '../../../../core/contracts/api_contract.dart';

/// Why the server put a range in today's revision.
enum RevisionReason { weak, due }

/// The learner's own rating. It is not teacher-verified evidence.
enum SelfCheck { strong, ok, weak }

class RevisionTask {
  const RevisionTask({
    required this.id,
    required this.surah,
    required this.fromAyah,
    required this.toAyah,
    required this.reason,
    required this.minutes,
    this.rating,
  });

  final String id;
  final LocalizedText surah;
  final int fromAyah;
  final int toAyah;
  final RevisionReason reason;

  /// Estimated time, from the server.
  final int minutes;

  /// Set once the task is done.
  final SelfCheck? rating;
}
