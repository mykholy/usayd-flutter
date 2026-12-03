import '../../../../core/contracts/api_contract.dart';
import '../entities/schedule_entities.dart';

/// Data port for the schedule. Booking actions are online-only.
abstract interface class ScheduleRepository {
  @OperationId('get_bookings')
  Future<ScheduleView> getBookings();
}
