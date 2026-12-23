import '../../../../core/common/models/failure.dart';
import '../../domain/entities/lesson_change_entities.dart';

/// Remote data source for LessonChangeRepository (PROPOSED APIs, USYD-781).
abstract interface class LessonChangeRemoteDataSource {
  Future<LessonManage> getManage(String bookingId);

  Future<CancelPreview> previewCancel(String bookingId);

  Future<CancelResult> cancel({
    required String bookingId,
    required String previewId,
    required String idempotencyKey,
  });

  Future<SlotOptions> getRescheduleSlots({
    required String bookingId,
    required DateTime fromUtc,
    required DateTime toUtc,
  });

  Future<RescheduleResult> reschedule({
    required String bookingId,
    required DateTime newStartUtc,
    required String idempotencyKey,
  });

  Future<MakeupOffer> getMakeupOffer(String offerId);

  Future<DateTime> acceptMakeup({
    required String offerId,
    required DateTime startUtc,
    required String idempotencyKey,
  });

  Future<void> keepCredit({
    required String offerId,
    required String idempotencyKey,
  });

  Future<CreditsLeft> getCreditsLeft();
}

/// Production binding until the endpoints are approved: every call fails with
/// `NOT_INTEGRATED` (no fabricated data).
class PendingLessonChangeRemoteDataSource
    implements LessonChangeRemoteDataSource {
  const PendingLessonChangeRemoteDataSource();

  @override
  Future<LessonManage> getManage(String bookingId) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<CancelPreview> previewCancel(String bookingId) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<CancelResult> cancel({
    required String bookingId,
    required String previewId,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<SlotOptions> getRescheduleSlots({
    required String bookingId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<RescheduleResult> reschedule({
    required String bookingId,
    required DateTime newStartUtc,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<MakeupOffer> getMakeupOffer(String offerId) =>
      Future.error(const Failure.notIntegrated());

  @override
  Future<DateTime> acceptMakeup({
    required String offerId,
    required DateTime startUtc,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<void> keepCredit({
    required String offerId,
    required String idempotencyKey,
  }) => Future.error(const Failure.notIntegrated());

  @override
  Future<CreditsLeft> getCreditsLeft() =>
      Future.error(const Failure.notIntegrated());
}
