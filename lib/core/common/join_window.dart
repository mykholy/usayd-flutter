import '../contracts/learning_models.dart';

/// When a learner may enter a lesson (S02 copy: “ten minutes before”):
/// from [lead] before the start until the end. Without an end time the
/// lesson is assumed to last [fallbackLength]. Cancelled bookings never
/// open. Client-side UX only — the server authorises every join.
abstract final class JoinWindow {
  static const lead = Duration(minutes: 10);
  static const fallbackLength = Duration(hours: 1);

  static DateTime opensAt(Booking b) => b.startAt.subtract(lead);

  static DateTime closesAt(Booking b) =>
      b.endAt ?? b.startAt.add(fallbackLength);

  static bool isOpen(Booking b, DateTime nowUtc) =>
      b.status != BookingStatus.cancelled &&
      !nowUtc.isBefore(opensAt(b)) &&
      nowUtc.isBefore(closesAt(b));

  static bool hasEnded(Booking b, DateTime nowUtc) =>
      !nowUtc.isBefore(closesAt(b));
}
