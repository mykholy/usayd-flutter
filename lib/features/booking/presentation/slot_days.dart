import '../../../core/l10n/usayd_format.dart';
import '../domain/entities/booking_entities.dart';

/// Slots by calendar day in the learner's zone (keys are UTC midnights),
/// soonest first. A late slot can fall on another day than the teacher's.
Map<DateTime, List<TeacherSlot>> slotsByDay(
  List<TeacherSlot> slots,
  String zoneId,
) {
  const format = UsaydFormat('en');
  final out = <DateTime, List<TeacherSlot>>{};
  final sorted = [...slots]..sort((a, b) => a.startUtc.compareTo(b.startUtc));
  for (final slot in sorted) {
    final local = format.inZone(slot.startUtc, zoneId);
    final day = DateTime.utc(local.year, local.month, local.day);
    (out[day] ??= []).add(slot);
  }
  return out;
}
