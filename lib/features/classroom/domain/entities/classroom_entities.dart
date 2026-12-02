import '../../../../core/contracts/api_contract.dart';
import '../../../../core/contracts/session_models.dart';

/// Classroom session after join (UX-MOBILE-003).
class ClassroomSession {
  const ClassroomSession({
    required this.join,
    required this.readerSurah,
    required this.readerAyahs,
  });

  final JoinResponse join;

  @ApiGap('Reader position comes from the lesson; O-06 reference source.')
  final LocalizedText readerSurah;
  final List<int> readerAyahs;

  /// Recording/AI show only when provider-verified AND consented (O-05).
  bool get recordingCapable => join.capabilities['recording'] == true;
}
