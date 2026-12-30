import '../../teacher/domain/entities/teacher_entities.dart';
import '../domain/entities/teacher_session.dart';

/// Puts what was marked in the lesson into the report draft (USYD-764).
/// A marked segment starts as “needs strengthening” unless the teacher has
/// already chosen; nothing is ever set to verified, and attendance is left
/// alone. An earlier note is kept.
ReportDraft prefillReport(
  ReportDraft draft, {
  required List<MistakeMark> marks,
  required List<String> noteLines,
}) {
  final marked = {for (final m in marks) ?m.range.segmentId};
  return draft.copyWith(
    segments: [
      for (final s in draft.segments)
        s.result == null && marked.contains(s.id)
            ? ReportSegment(
                id: s.id,
                label: s.label,
                result: SegmentResult.strengthen,
              )
            : s,
    ],
    note: [draft.note, ...noteLines].where((l) => l.isNotEmpty).join('\n'),
  );
}
