import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/usecases/get_schedule_usecase.dart';

/// UX-MOBILE-004 / S04 · get_bookings.
class ScheduleViewModel {
  ScheduleViewModel({required GetScheduleUseCase getSchedule})
    : _getSchedule = getSchedule;

  final GetScheduleUseCase _getSchedule;
  bool _isDisposed = false;

  final GenericCubit<ScheduleView?> schedule = GenericCubit(null);

  /// Upcoming (true) / Past (false).
  final GenericCubit<bool> showUpcoming = GenericCubit(true);

  Future<void> load() => schedule.load(() => _getSchedule(const NoParams()));

  void selectUpcoming(bool upcoming) => showUpcoming.onUpdateData(upcoming);

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    schedule.close();
    showUpcoming.close();
  }
}
