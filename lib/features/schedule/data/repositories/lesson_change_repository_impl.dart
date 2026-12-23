import '../../../../core/network/failure_mapper.dart';
import '../../domain/entities/lesson_change_entities.dart';
import '../../domain/repositories/lesson_change_repository.dart';
import '../datasources/lesson_change_remote_data_source.dart';

/// LessonChangeRepository backed by [LessonChangeRemoteDataSource].
class LessonChangeRepositoryImpl implements LessonChangeRepository {
  const LessonChangeRepositoryImpl(this._remote);

  final LessonChangeRemoteDataSource _remote;

  @override
  Future<LessonManage> getManage(String bookingId) =>
      guardFailure(() => _remote.getManage(bookingId));

  @override
  Future<CancelPreview> previewCancel(String bookingId) =>
      guardFailure(() => _remote.previewCancel(bookingId));

  @override
  Future<CancelResult> cancel({
    required String bookingId,
    required String previewId,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.cancel(
      bookingId: bookingId,
      previewId: previewId,
      idempotencyKey: idempotencyKey,
    ),
  );

  @override
  Future<SlotOptions> getRescheduleSlots({
    required String bookingId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => guardFailure(
    () => _remote.getRescheduleSlots(
      bookingId: bookingId,
      fromUtc: fromUtc,
      toUtc: toUtc,
    ),
  );

  @override
  Future<RescheduleResult> reschedule({
    required String bookingId,
    required DateTime newStartUtc,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.reschedule(
      bookingId: bookingId,
      newStartUtc: newStartUtc,
      idempotencyKey: idempotencyKey,
    ),
  );

  @override
  Future<MakeupOffer> getMakeupOffer(String offerId) =>
      guardFailure(() => _remote.getMakeupOffer(offerId));

  @override
  Future<DateTime> acceptMakeup({
    required String offerId,
    required DateTime startUtc,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.acceptMakeup(
      offerId: offerId,
      startUtc: startUtc,
      idempotencyKey: idempotencyKey,
    ),
  );

  @override
  Future<void> keepCredit({
    required String offerId,
    required String idempotencyKey,
  }) => guardFailure(
    () => _remote.keepCredit(offerId: offerId, idempotencyKey: idempotencyKey),
  );

  @override
  Future<CreditsLeft> getCreditsLeft() => guardFailure(_remote.getCreditsLeft);
}
