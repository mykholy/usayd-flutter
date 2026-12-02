import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/features/teacher/domain/entities/teacher_entities.dart';
import 'package:usayd_flutter/features/teacher/domain/usecases/get_teacher_day_usecase.dart';

/// UX-MOBILE-009 · get_bookings (teacher role).
class TeacherTodayViewModel {
  TeacherTodayViewModel({
    required GetTeacherDayUseCase getDay,
    required Clock clock,
  }) : _getDay = getDay,
       _clock = clock;

  final GetTeacherDayUseCase _getDay;
  final Clock _clock;
  bool _isDisposed = false;

  final GenericCubit<TeacherDayView?> day = GenericCubit(null);

  Future<void> load() => day.load(() => _getDay(const NoParams()));

  /// Minutes until the first upcoming lesson, or null when none is ahead.
  int? minutesToFirst(TeacherDayView view) {
    final now = _clock.nowUtc();
    for (final l in view.lessons) {
      final start = l.entry.booking.startAt;
      if (start.isAfter(now)) return start.difference(now).inMinutes;
    }
    return null;
  }

  /// The next lesson that has not started yet (gets the Start button).
  TeacherLesson? nextLesson(TeacherDayView view) {
    final now = _clock.nowUtc();
    for (final l in view.lessons) {
      if (l.entry.booking.startAt
          .add(const Duration(minutes: 45))
          .isAfter(now)) {
        return l;
      }
    }
    return null;
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    day.close();
  }
}
