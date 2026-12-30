import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../../core/common/clock.dart';
import '../../../../core/common/idempotency_key.dart';
import '../../../../core/common/models/failure.dart';
import '../../domain/entities/booking_entities.dart';
import '../../domain/repositories/booking_repository.dart';

enum BookingStep { choose, review, sending, done }

enum BookingProblem { none, slotTaken, noCredits, failed }

/// What the learner has picked so far, and where they are.
class BookingState {
  const BookingState({
    this.step = BookingStep.choose,
    this.problem = BookingProblem.none,
    this.type,
    this.day,
    this.slot,
    this.lesson,
  });

  final BookingStep step;
  final BookingProblem problem;
  final LessonType? type;

  /// Local calendar day in the learner's zone, as a UTC midnight key.
  final DateTime? day;
  final TeacherSlot? slot;
  final BookedLesson? lesson;

  /// [problem] is cleared unless given.
  BookingState copyWith({
    BookingStep? step,
    BookingProblem problem = BookingProblem.none,
    DateTime? day,
    TeacherSlot? slot,
    bool clearSlot = false,
    BookedLesson? lesson,
  }) => BookingState(
    step: step ?? this.step,
    problem: problem,
    type: type,
    day: day ?? this.day,
    slot: clearSlot ? null : slot ?? this.slot,
    lesson: lesson ?? this.lesson,
  );
}

/// UX-LEARNER-008 · lesson type, time, review, done. The server decides what
/// is free and what it costs.
class BookingViewModel {
  BookingViewModel({
    required BookingRepository repository,
    required Clock clock,
    required this.teacherId,
  }) : _repository = repository,
       _clock = clock;

  static const horizonDays = 14;

  final BookingRepository _repository;
  final Clock _clock;
  final String teacherId;
  bool _isDisposed = false;

  /// One key per chosen lesson and time, so a retry never books twice.
  String _key = newIdempotencyKey();
  String? _keyFor;

  final GenericCubit<BookingOptions?> options = GenericCubit(null);
  final GenericCubit<List<TeacherSlot>?> slots = GenericCubit(null);
  final GenericCubit<BookingState> state = GenericCubit(const BookingState());

  BookingState get _now => state.state.data;
  DateTime get nowUtc => _clock.nowUtc();

  Future<void> load() async {
    final ok = await options.load(() => _repository.getOptions(teacherId));
    final types = options.state.data?.types ?? const <LessonType>[];
    if (ok && types.isNotEmpty) await chooseType(_now.type ?? types.first);
  }

  Future<void> chooseType(LessonType type) async {
    state.onUpdateData(BookingState(type: type));
    await _loadSlots(type);
  }

  Future<bool> _loadSlots(LessonType type) => slots.load(() {
    final now = nowUtc;
    return _repository.getSlots(
      teacherId: teacherId,
      typeId: type.id,
      fromUtc: now,
      toUtc: now.add(const Duration(days: horizonDays)),
    );
  });

  void chooseDay(DateTime day) =>
      state.onUpdateData(_now.copyWith(day: day, clearSlot: true));

  void chooseSlot(TeacherSlot slot) {
    if (slot.openAt(nowUtc)) state.onUpdateData(_now.copyWith(slot: slot));
  }

  void review() {
    final type = _now.type;
    final o = options.state.data;
    if (type == null || o == null || _now.slot == null) return;
    state.onUpdateData(
      o.affords(type)
          ? _now.copyWith(step: BookingStep.review)
          : _now.copyWith(problem: BookingProblem.noCredits),
    );
  }

  void change() => state.onUpdateData(_now.copyWith(step: BookingStep.choose));

  Future<void> confirm() async {
    final type = _now.type;
    final slot = _now.slot;
    if (_now.step != BookingStep.review || type == null || slot == null) return;
    final decision = '${type.id}|${slot.startUtc.toIso8601String()}';
    if (_keyFor != decision) {
      _key = newIdempotencyKey();
      _keyFor = decision;
    }
    state.onUpdateData(_now.copyWith(step: BookingStep.sending));
    try {
      final lesson = await _repository.book(
        teacherId: teacherId,
        typeId: type.id,
        startUtc: slot.startUtc,
        idempotencyKey: _key,
      );
      if (_isDisposed) return;
      state.onUpdateData(_now.copyWith(step: BookingStep.done, lesson: lesson));
    } on Failure catch (f) {
      if (_isDisposed) return;
      switch (f.errorMessage) {
        case 'SLOT_TAKEN':
          state.onUpdateData(
            _now.copyWith(
              step: BookingStep.choose,
              problem: BookingProblem.slotTaken,
              clearSlot: true,
            ),
          );
          await _loadSlots(type);
        case 'NOT_ENOUGH_CREDITS':
          state.onUpdateData(
            _now.copyWith(
              step: BookingStep.choose,
              problem: BookingProblem.noCredits,
            ),
          );
        default:
          state.onUpdateData(
            _now.copyWith(
              step: BookingStep.review,
              problem: BookingProblem.failed,
            ),
          );
      }
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    options.close();
    slots.close();
    state.close();
  }
}
