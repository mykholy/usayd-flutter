import '../../../../core/contracts/api_contract.dart';
import '../entities/booking_entities.dart';

/// Booking a lesson (USYD-761, UX-LEARNER-008). Throws `Failure`; conflicts
/// use `SLOT_TAKEN` or `NOT_ENOUGH_CREDITS` in `Failure.errorMessage`. None
/// of these operations is approved yet.
abstract interface class BookingRepository {
  @ProposedApi('USYD-464', 'get__v1_teachers_id_booking_options')
  Future<BookingOptions> getOptions(String teacherId);

  @ProposedApi('USYD-415', 'get__v1_teachers_id_slots')
  Future<List<TeacherSlot>> getSlots({
    required String teacherId,
    required String typeId,
    required DateTime fromUtc,
    required DateTime toUtc,
  });

  /// The same [idempotencyKey] on a retry never books twice.
  @ProposedApi('USYD-358', 'post__bookings')
  Future<BookedLesson> book({
    required String teacherId,
    required String typeId,
    required DateTime startUtc,
    required String idempotencyKey,
  });
}
