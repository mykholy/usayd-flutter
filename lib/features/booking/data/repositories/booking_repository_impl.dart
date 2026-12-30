import '../../domain/entities/booking_entities.dart';
import '../../domain/repositories/booking_repository.dart';
import '../datasources/booking_remote_data_source.dart';

class BookingRepositoryImpl implements BookingRepository {
  const BookingRepositoryImpl(this._remote);

  final BookingRemoteDataSource _remote;

  @override
  Future<BookingOptions> getOptions(String teacherId) =>
      _remote.getOptions(teacherId);

  @override
  Future<List<TeacherSlot>> getSlots({
    required String teacherId,
    required String typeId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => _remote.getSlots(
    teacherId: teacherId,
    typeId: typeId,
    fromUtc: fromUtc,
    toUtc: toUtc,
  );

  @override
  Future<BookedLesson> book({
    required String teacherId,
    required String typeId,
    required DateTime startUtc,
    required String idempotencyKey,
  }) => _remote.book(
    teacherId: teacherId,
    typeId: typeId,
    startUtc: startUtc,
    idempotencyKey: idempotencyKey,
  );
}
