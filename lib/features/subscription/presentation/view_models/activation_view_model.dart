import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/activation_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/activation_repository.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/lesson_calendar.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/resubscribe_prefill.dart';

/// What the calendar did the last time the learner asked.
enum CalendarState { idle, adding, added, denied, unavailable, failed }

/// USYD-778 · the welcome after the server confirms the payment: the plan,
/// the lessons it booked, and putting them in the calendar. Only what the
/// server says is shown; a retry asks the server again.
class ActivationViewModel {
  ActivationViewModel({
    required ActivationRepository repository,
    required LessonCalendar calendar,
  }) : _repository = repository,
       _calendar = calendar;

  final ActivationRepository _repository;
  final LessonCalendar _calendar;
  bool _isDisposed = false;

  final GenericCubit<Activation?> activation = GenericCubit(null);
  final GenericCubit<CalendarState> calendarState = GenericCubit(
    CalendarState.idle,
  );

  /// The lessons already in the calendar.
  final GenericCubit<Set<String>> inCalendar = GenericCubit(const {});

  Future<void> load() => activation.load(_repository.getActivation);

  /// The first booked lesson, for the countdown.
  BookedLesson? get first {
    final lessons = activation.state.data?.lessons ?? const [];
    if (lessons.isEmpty) return null;
    return lessons.reduce((a, b) => a.startUtc.isBefore(b.startUtc) ? a : b);
  }

  Future<void> addAll() => _add(activation.state.data?.lessons ?? const []);

  Future<void> addOne(BookedLesson lesson) => _add([lesson]);

  Future<void> _add(List<BookedLesson> lessons) async {
    if (lessons.isEmpty || calendarState.state.data == CalendarState.adding) {
      return;
    }
    calendarState.onUpdateData(CalendarState.adding);
    final outcome = await _calendar.add([
      for (final l in lessons)
        CalendarEntry(
          lessonId: l.id,
          teacherName: l.teacherName,
          startUtc: l.startUtc,
          minutes: l.minutes,
        ),
    ]);
    if (_isDisposed) return;
    if (outcome == CalendarOutcome.added) {
      inCalendar.onUpdateData({
        ...inCalendar.state.data,
        ...lessons.map((l) => l.id),
      });
    }
    calendarState.onUpdateData(switch (outcome) {
      CalendarOutcome.added => CalendarState.added,
      CalendarOutcome.denied => CalendarState.denied,
      CalendarOutcome.unavailable => CalendarState.unavailable,
      CalendarOutcome.failed => CalendarState.failed,
    });
  }

  /// After the learner was told how to allow it: the system settings.
  Future<bool> openSettings() => _calendar.openSettings();

  /// Fills the draft to book the lessons that are left (G5). Returns false
  /// when the server gave nothing to prefill.
  bool prepareBooking(SubscribeDraft draft) {
    final offer = activation.state.data?.bookOffer;
    if (offer == null) return false;
    prefillResubscribe(draft, offer);
    return true;
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    activation.close();
    calendarState.close();
    inCalendar.close();
  }
}
