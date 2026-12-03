import 'dart:async';

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/join_window.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/shared_views.dart';
import 'package:usayd_flutter/features/schedule/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/schedule/domain/usecases/get_schedule_usecase.dart';

/// UX-MOBILE-004 · get_bookings.
///
/// [now] advances exactly when an upcoming lesson's join window opens or
/// closes, so “Join lesson” switches on at the right minute without a
/// reload (one timer, re-armed after each boundary).
class ScheduleViewModel {
  ScheduleViewModel({
    required GetScheduleUseCase getSchedule,
    required Clock clock,
  }) : _getSchedule = getSchedule,
       _clock = clock,
       now = GenericCubit(clock.nowUtc());

  final GetScheduleUseCase _getSchedule;
  final Clock _clock;
  bool _isDisposed = false;
  Timer? _boundary;

  final GenericCubit<ScheduleView?> schedule = GenericCubit(null);

  /// Upcoming (true) / Past (false).
  final GenericCubit<bool> showUpcoming = GenericCubit(true);

  /// Wall clock as of the last join-window boundary.
  final GenericCubit<DateTime> now;

  Future<void> load() async {
    await schedule.load(() => _getSchedule(const NoParams()));
    _tick();
  }

  void selectUpcoming(bool upcoming) => showUpcoming.onUpdateData(upcoming);

  bool canJoin(LessonEntry lesson) =>
      JoinWindow.isOpen(lesson.booking, now.state.data);

  bool hasEnded(LessonEntry lesson) =>
      JoinWindow.hasEnded(lesson.booking, now.state.data);

  void _tick() {
    if (_isDisposed) return;
    final current = _clock.nowUtc();
    now.onUpdateData(current);
    _boundary?.cancel();
    DateTime? next;
    for (final l in schedule.state.data?.upcoming ?? const <LessonEntry>[]) {
      for (final t in [
        JoinWindow.opensAt(l.booking),
        JoinWindow.closesAt(l.booking),
      ]) {
        if (t.isAfter(current) && (next == null || t.isBefore(next))) {
          next = t;
        }
      }
    }
    if (next != null) _boundary = Timer(next.difference(current), _tick);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    _boundary?.cancel();
    schedule.close();
    showUpcoming.close();
    now.close();
  }
}
