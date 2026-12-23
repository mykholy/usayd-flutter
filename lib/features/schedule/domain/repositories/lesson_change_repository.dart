import '../../../../core/contracts/api_contract.dart';
import '../entities/lesson_change_entities.dart';

/// Data port for changing a booked lesson (USYD-781). Throws `Failure`.
///
/// None of these operations is approved yet. The cancel, reschedule and
/// reschedule-request ones are in the backend plan (USYD-486, 359, 416, still
/// PROPOSED_UNAPPROVED / BASELINE_DRAFT); the rest are new gaps raised in
/// USYD-781. Production binds a data source that reports `NOT_INTEGRATED`,
/// and the whole flow stays behind `lesson_changes_v1`.
///
/// Conflicts use these codes in `Failure.errorMessage`: `OUTCOME_CHANGED`
/// (the cancel window moved), `SLOT_TAKEN`, `OFFER_EXPIRED`.
abstract interface class LessonChangeRepository {
  /// Which changes the server allows for this lesson, and anything pending.
  @ProposedApi('USYD-781', 'get__v1_bookings_id_manage')
  Future<LessonManage> getManage(String bookingId);

  /// What cancelling would do to the credit.
  @ProposedApi('USYD-781', 'post__v1_bookings_id_cancel_preview')
  Future<CancelPreview> previewCancel(String bookingId);

  /// Cancels, confirming the previewed outcome. A cancelled lesson cannot be
  /// undone. Fails with `OUTCOME_CHANGED` when the outcome is no longer the
  /// previewed one. The same [idempotencyKey] on a retry never cancels twice.
  @ProposedApi('USYD-486', 'cancelBooking')
  Future<CancelResult> cancel({
    required String bookingId,
    required String previewId,
    required String idempotencyKey,
  });

  /// Free slots with the same teacher, in both zones (USYD-359, 415).
  @ProposedApi('USYD-781', 'get__v1_bookings_id_reschedule_slots')
  Future<SlotOptions> getRescheduleSlots({
    required String bookingId,
    required DateTime fromUtc,
    required DateTime toUtc,
  });

  /// Moves the lesson, or sends a request the teacher must approve. The
  /// original stays booked until confirmed. Fails with `SLOT_TAKEN`.
  @ProposedApi('USYD-359', 'post__bookings__bookingId__reschedule')
  Future<RescheduleResult> reschedule({
    required String bookingId,
    required DateTime newStartUtc,
    required String idempotencyKey,
  });

  /// A makeup offer (teacher absence or platform cancel, USYD-153).
  @ProposedApi('USYD-781', 'get__v1_makeup_offers_id')
  Future<MakeupOffer> getMakeupOffer(String offerId);

  /// Books a makeup lesson with the credit that was returned. Fails with
  /// `SLOT_TAKEN` or `OFFER_EXPIRED`.
  @ProposedApi('USYD-781', 'post__v1_makeup_offers_id_accept')
  Future<DateTime> acceptMakeup({
    required String offerId,
    required DateTime startUtc,
    required String idempotencyKey,
  });

  /// Keeps the returned credit instead of booking a makeup now.
  @ProposedApi('USYD-781', 'post__v1_makeup_offers_id_keep_credit')
  Future<void> keepCredit({
    required String offerId,
    required String idempotencyKey,
  });

  /// Credits for an extra lesson (USYD-771 G6).
  @ProposedApi('USYD-771', 'get__v1_me_credits')
  Future<CreditsLeft> getCreditsLeft();
}
