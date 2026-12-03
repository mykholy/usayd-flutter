import '../../../../core/contracts/api_contract.dart';

/// Map status of one juz. Comes only from teacher-verified evidence.
enum JuzStatus { verified, reviewDue, inProgress, strengthen, notStarted }

/// One juz on the map.
class JuzProgress {
  const JuzProgress({required this.juz, required this.status});

  final int juz;
  final JuzStatus status;
}

/// Memory map (UX-MOBILE-005).
class MemoryMapView {
  const MemoryMapView({required this.juz});

  /// Ordered 30 → 1 as in the design.
  @ApiGap(
    'MemorySegment.quran_reference_id → juz needs the licensed reference '
    'source (O-06); no segment state maps to “Strengthen”.',
  )
  final List<JuzProgress> juz;

  /// First juz due for review, highlighted under the grid.
  JuzProgress? get firstReviewDue {
    for (final j in juz) {
      if (j.status == JuzStatus.reviewDue) return j;
    }
    return null;
  }
}
