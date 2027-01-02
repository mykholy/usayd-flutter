import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../../core/common/clock.dart';
import '../../../../core/common/idempotency_key.dart';
import '../../../../core/common/models/failure.dart';
import '../../domain/assessment_entities.dart';
import '../../domain/assessment_repository.dart';

enum AssessmentStep { about, time, contact, confirm, sending, booked }

enum AssessmentProblem { none, slotTaken, used, checkFailed, failed }

class AssessmentState {
  const AssessmentState({
    this.step = AssessmentStep.about,
    this.answers = const AssessmentAnswers(),
    this.slots,
    this.slot,
    this.booking,
    this.problem = AssessmentProblem.none,
    this.loading = false,
    this.waitlisted = false,
  });

  final AssessmentStep step;
  final AssessmentAnswers answers;

  /// Null until asked for.
  final List<AssessmentSlot>? slots;
  final AssessmentSlot? slot;
  final AssessmentBooking? booking;
  final AssessmentProblem problem;
  final bool loading;
  final bool waitlisted;

  /// [problem] is cleared unless given.
  AssessmentState copyWith({
    AssessmentStep? step,
    AssessmentAnswers? answers,
    List<AssessmentSlot>? slots,
    AssessmentSlot? slot,
    bool clearSlots = false,
    bool clearSlot = false,
    AssessmentBooking? booking,
    AssessmentProblem problem = AssessmentProblem.none,
    bool loading = false,
    bool? waitlisted,
  }) => AssessmentState(
    step: step ?? this.step,
    answers: answers ?? this.answers,
    slots: clearSlots ? null : slots ?? this.slots,
    slot: clearSlot || clearSlots ? null : slot ?? this.slot,
    booking: booking ?? this.booking,
    problem: problem,
    loading: loading,
    waitlisted: waitlisted ?? this.waitlisted,
  );
}

/// USYD-774 · about you → time → contact → confirm → booked. The server
/// decides who may book and which times are free.
class AssessmentViewModel {
  AssessmentViewModel({
    required AssessmentRepository repository,
    required Clock clock,
    this.teacherId,
  }) : _repository = repository,
       _clock = clock;

  final AssessmentRepository _repository;
  final Clock _clock;
  final String? teacherId;
  bool _isDisposed = false;
  String _key = newIdempotencyKey();

  final GenericCubit<AssessmentStatus?> status = GenericCubit(null);
  final GenericCubit<AssessmentState> state = GenericCubit(
    const AssessmentState(),
  );

  AssessmentState get _now => state.state.data;

  Future<void> load() => status.load(_repository.getStatus);

  /// A different answer means different times and another request.
  void answer(AssessmentAnswers answers) {
    _key = newIdempotencyKey();
    _set(_now.copyWith(answers: answers, clearSlots: true, waitlisted: false));
  }

  Future<void> showTimes() async {
    if (!_now.answers.complete) return;
    _set(_now.copyWith(step: AssessmentStep.time, loading: true));
    try {
      final slots = await _repository.getSlots(
        answers: _now.answers,
        teacherId: teacherId,
      );
      _set(_now.copyWith(slots: _sorted(slots)));
    } on Failure {
      _set(_now.copyWith(problem: AssessmentProblem.failed));
    }
  }

  List<AssessmentSlot> _sorted(List<AssessmentSlot> slots) =>
      [...slots]..sort((a, b) => a.startUtc.compareTo(b.startUtc));

  bool get noFreeSlot {
    final slots = _now.slots;
    return slots != null && !slots.any((s) => s.openAt(_clock.nowUtc()));
  }

  void pick(AssessmentSlot slot) {
    if (!slot.openAt(_clock.nowUtc())) return;
    _key = newIdempotencyKey();
    _set(_now.copyWith(slot: slot));
  }

  Future<void> joinWaitlist() async {
    _set(_now.copyWith(loading: true));
    try {
      await _repository.joinWaitlist(_now.answers);
      _set(_now.copyWith(waitlisted: true));
    } on Failure {
      _set(_now.copyWith(problem: AssessmentProblem.failed));
    }
  }

  void next() {
    final to = switch (_now.step) {
      AssessmentStep.time when _now.slot != null => AssessmentStep.contact,
      AssessmentStep.contact => AssessmentStep.confirm,
      _ => null,
    };
    if (to != null) _set(_now.copyWith(step: to));
  }

  /// False when there is no earlier step: the screen leaves.
  bool back() {
    final to = switch (_now.step) {
      AssessmentStep.time => AssessmentStep.about,
      AssessmentStep.contact => AssessmentStep.time,
      AssessmentStep.confirm => AssessmentStep.contact,
      _ => null,
    };
    if (to != null) _set(_now.copyWith(step: to));
    return to != null;
  }

  Future<void> confirm() async {
    final slot = _now.slot;
    if (_now.step != AssessmentStep.confirm || slot == null) return;
    _set(_now.copyWith(step: AssessmentStep.sending));
    try {
      final booking = await _repository.book(
        answers: _now.answers,
        slotId: slot.id,
        idempotencyKey: _key,
      );
      _set(_now.copyWith(step: AssessmentStep.booked, booking: booking));
    } on Failure catch (f) {
      switch (f.errorMessage) {
        case 'SLOT_TAKEN':
          _set(
            _now.copyWith(
              step: AssessmentStep.time,
              clearSlots: true,
              problem: AssessmentProblem.slotTaken,
              loading: true,
            ),
          );
          await _reload(AssessmentProblem.slotTaken);
        case 'ASSESSMENT_USED':
          _set(_now.copyWith(step: AssessmentStep.about));
          await load();
        case 'CHECK_FAILED':
          _set(
            _now.copyWith(
              step: AssessmentStep.confirm,
              problem: AssessmentProblem.checkFailed,
            ),
          );
        default:
          // The same key: a retry never books twice.
          _set(
            _now.copyWith(
              step: AssessmentStep.confirm,
              problem: AssessmentProblem.failed,
            ),
          );
      }
    }
  }

  Future<void> _reload(AssessmentProblem keep) async {
    try {
      final slots = await _repository.getSlots(
        answers: _now.answers,
        teacherId: teacherId,
      );
      _set(_now.copyWith(slots: _sorted(slots), problem: keep));
    } on Failure {
      _set(_now.copyWith(problem: AssessmentProblem.failed));
    }
  }

  void _set(AssessmentState next) {
    if (!_isDisposed) state.onUpdateData(next);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    status.close();
    state.close();
  }
}
