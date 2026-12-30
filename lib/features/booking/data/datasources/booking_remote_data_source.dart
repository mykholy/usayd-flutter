import '../../../../core/common/models/failure.dart';
import '../../domain/entities/booking_entities.dart';

/// Remote data source for BookingRepository (PROPOSED APIs, USYD-761).
abstract interface class BookingRemoteDataSource {
  Future<BookingOptions> getOptions(String teacherId);

  Future<List<TeacherSlot>> getSlots({
    required String teacherId,
    required String typeId,
    required DateTime fromUtc,
    required DateTime toUtc,
  });

  Future<BookedLesson> book({
    required String teacherId,
    required String typeId,
    required DateTime startUtc,
    required String idempotencyKey,
  });
}

/// Production binding until the endpoints are approved: every call fails with
/// `NOT_INTEGRATED`.
class PendingBookingRemoteDataSource implements BookingRemoteDataSource {
  const PendingBookingRemoteDataSource();

  Never _pending() => throw const Failure('NOT_INTEGRATED');

  @override
  Future<BookingOptions> getOptions(String teacherId) async => _pending();

  @override
  Future<List<TeacherSlot>> getSlots({
    required String teacherId,
    required String typeId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) async => _pending();

  @override
  Future<BookedLesson> book({
    required String teacherId,
    required String typeId,
    required DateTime startUtc,
    required String idempotencyKey,
  }) async => _pending();
}
