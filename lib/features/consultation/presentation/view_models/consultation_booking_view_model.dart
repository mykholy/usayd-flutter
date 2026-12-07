import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/l10n/usayd_format.dart';
import 'package:usayd_flutter/features/consultation/domain/entities/consultation_entities.dart';
import 'package:usayd_flutter/features/consultation/domain/repositories/consultation_repository.dart';

/// The teacher being booked and the learner's zone.
class BookingSetup {
  const BookingSetup({required this.teacher, required this.zoneId});

  final ConsultationTeacher teacher;
  final String zoneId;
}

/// What the learner has picked so far.
class BookingSelection {
  const BookingSelection({this.minutes, this.day, this.slot});

  final int? minutes;

  /// Local calendar day in the learner's zone, as a UTC midnight key.
  final DateTime? day;
  final ConsultationSlot? slot;

  BookingSelection copyWith({
    int? minutes,
    DateTime? day,
    ConsultationSlot? slot,
    bool clearSlot = false,
    bool clearDay = false,
  }) => BookingSelection(
    minutes: minutes ?? this.minutes,
    day: clearDay ? null : day ?? this.day,
    slot: clearSlot ? null : slot ?? this.slot,
  );
}

/// What happened to the last “continue” tap.
enum BookingOutcome { idle, holding, slotTaken, failed }

/// UX-MOBILE-019 · choose length, day and hour, then hold the slot for ten
/// minutes. The server decides prices and whether a slot is still free.
class ConsultationBookingViewModel {
  ConsultationBookingViewModel({
    required ConsultationRepository repository,
    required Clock clock,
    required this.teacherId,
  }) : _repository = repository,
       _clock = clock;

  static const horizonDays = 14;

  final ConsultationRepository _repository;
  final Clock _clock;
  final String teacherId;
  bool _isDisposed = false;

  final GenericCubit<BookingSetup?> setup = GenericCubit(null);
  final GenericCubit<List<ConsultationSlot>?> slots = GenericCubit(null);
  final GenericCubit<BookingSelection> selection = GenericCubit(
    const BookingSelection(),
  );
  final GenericCubit<BookingOutcome> outcome = GenericCubit(
    BookingOutcome.idle,
  );
  final GenericCubit<ConsultationHold?> hold = GenericCubit(null);

  Future<void> load() async {
    final ok = await setup.load(() async {
      final catalog = await _repository.listTeachers();
      final teacher = catalog.teachers.firstWhere(
        (t) => t.id == teacherId,
        orElse: () => throw const Failure('TEACHER_NOT_FOUND', code: 404),
      );
      return BookingSetup(teacher: teacher, zoneId: catalog.learnerZoneId);
    });
    final s = setup.state.data;
    if (ok && s != null && s.teacher.options.isNotEmpty) {
      await chooseMinutes(s.teacher.options.first.minutes);
    }
  }

  Future<void> chooseMinutes(int minutes) async {
    selection.onUpdateData(BookingSelection(minutes: minutes));
    await _loadSlots(minutes);
  }

  Future<void> _loadSlots(int minutes) {
    final now = _clock.nowUtc();
    return slots.load(
      () => _repository.listSlots(
        teacherId: teacherId,
        minutes: minutes,
        fromUtc: now,
        toUtc: now.add(const Duration(days: horizonDays)),
      ),
    );
  }

  void chooseDay(DateTime day) => selection.onUpdateData(
    selection.state.data.copyWith(day: day, clearSlot: true),
  );

  void chooseSlot(ConsultationSlot slot) =>
      selection.onUpdateData(selection.state.data.copyWith(slot: slot));

  /// Free and taken slots grouped by local day, soonest first.
  Map<DateTime, List<ConsultationSlot>> slotsByDay(String zoneId) {
    const f = UsaydFormat('en');
    final out = <DateTime, List<ConsultationSlot>>{};
    for (final s in slots.state.data ?? const <ConsultationSlot>[]) {
      final l = f.inZone(s.startUtc, zoneId);
      out.putIfAbsent(DateTime.utc(l.year, l.month, l.day), () => []).add(s);
    }
    return out;
  }

  /// Holds the chosen slot. On success [hold] carries the result.
  Future<void> holdSelected(String? question) async {
    final sel = selection.state.data;
    final slot = sel.slot;
    final minutes = sel.minutes;
    if (slot == null || minutes == null || slot.taken) return;
    outcome.onUpdateData(BookingOutcome.holding);
    try {
      final text = question?.trim();
      final h = await _repository.hold(
        teacherId: teacherId,
        minutes: minutes,
        startUtc: slot.startUtc,
        question: text == null || text.isEmpty ? null : text,
      );
      hold.onUpdateData(h);
      outcome.onUpdateData(BookingOutcome.idle);
    } on Failure catch (f) {
      if (f.errorMessage == 'SLOT_TAKEN') {
        outcome.onUpdateData(BookingOutcome.slotTaken);
        selection.onUpdateData(sel.copyWith(clearSlot: true));
        await _loadSlots(minutes);
      } else {
        outcome.onUpdateData(BookingOutcome.failed);
      }
    }
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    setup.close();
    slots.close();
    selection.close();
    outcome.close();
    hold.close();
  }
}
