import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/usecase/usecase.dart';
import 'package:usayd_flutter/core/contracts/shared_views.dart';
import 'package:usayd_flutter/features/today/domain/entities/today_entities.dart';
import 'package:usayd_flutter/features/today/domain/usecases/get_today_usecase.dart';

/// UX-MOBILE-002 / S02 · getLearnerLearningSummary.
class TodayViewModel {
  TodayViewModel({required GetTodayUseCase getToday, required Clock clock})
    : _getToday = getToday,
      _clock = clock;

  final GetTodayUseCase _getToday;
  final Clock _clock;
  bool _isDisposed = false;

  /// Joining opens this long before the start (S02 copy: ten minutes).
  static const joinWindow = Duration(minutes: 10);

  final GenericCubit<TodayView?> today = GenericCubit(null);

  /// “Dismiss” hides the suggestion locally for this session (UI only).
  final GenericCubit<bool> suggestionDismissed = GenericCubit(false);

  Future<void> load() => today.load(() => _getToday(const NoParams()));

  DateTime now() => _clock.nowUtc();

  /// Join is enabled only inside the window (10 min before → end).
  bool canJoin(LessonEntry lesson) {
    final now = _clock.nowUtc();
    final start = lesson.booking.startAt;
    final end = lesson.booking.endAt ?? start.add(const Duration(hours: 1));
    return !now.isBefore(start.subtract(joinWindow)) && now.isBefore(end);
  }

  void dismissSuggestion() => suggestionDismissed.onUpdateData(true);

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    today.close();
    suggestionDismissed.close();
  }
}
