import 'consultation_entities.dart';

/// A paid request as its teacher sees it (USYD-801). Only what the teacher
/// needs: the learner's first name and question, never contact details.
class ConsultationRequest {
  const ConsultationRequest({
    required this.id,
    required this.learnerFirstName,
    required this.startUtc,
    required this.minutes,
    required this.status,
    required this.teacherZoneId,
    this.question,
    this.needsDecision = false,
  });

  final String id;
  final String learnerFirstName;
  final DateTime startUtc;
  final int minutes;
  final ConsultationStatus status;

  /// The teacher's IANA time zone, for showing the time.
  final String teacherZoneId;
  final String? question;

  /// The server's call: whether the teacher is asked to accept or decline
  /// (USYD-808 F5 may confirm automatically).
  final bool needsDecision;
}
