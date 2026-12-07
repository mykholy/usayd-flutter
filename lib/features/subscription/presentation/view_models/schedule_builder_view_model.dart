import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/features/subscription/domain/entities/schedule_entities.dart';
import 'package:usayd_flutter/features/subscription/domain/repositories/subscription_repository.dart';
import 'package:usayd_flutter/features/subscription/domain/schedule_planner.dart';
import 'package:usayd_flutter/features/subscription/presentation/view_models/plan_sheet_view_model.dart';

/// What the schedule step works on: the teacher's free times and the plan.
class ScheduleSetup {
  const ScheduleSetup({
    required this.availability,
    required this.lessonsPerMonth,
    required this.horizonDays,
  });

  final TeacherAvailability availability;
  final int lessonsPerMonth;
  final int horizonDays;

  int get perWeek => SchedulePlanner.perWeek(lessonsPerMonth);
}

/// The dates the pattern gives and how they sit against the teacher.
class ScheduleView {
  const ScheduleView({
    required this.pattern,
    required this.lessons,
    required this.check,
    required this.learnerZoneId,
  });

  final WeeklyPattern pattern;
  final List<PlannedLesson> lessons;
  final ScheduleCheck check;
  final String learnerZoneId;
}

/// USYD-775 · pick the weekdays and times of the plan, see every date of the
/// first cycle in both zones, and swap a single busy date. The pattern, the
/// swaps and the zone live in [SubscribeDraft], so going back from the
/// review step keeps them.
class ScheduleBuilderViewModel {
  ScheduleBuilderViewModel({
    required SubscriptionRepository repository,
    required Clock clock,
    required SubscribeDraft draft,
  }) : _repository = repository,
       _clock = clock,
       _draft = draft;

  static const horizonDays = 60;
  static const defaultMinute = 19 * 60;

  final SubscriptionRepository _repository;
  final Clock _clock;
  final SubscribeDraft _draft;
  bool _isDisposed = false;

  /// Original instant → the instant the learner swapped it to.
  final _swaps = <DateTime, DateTime>{};

  final GenericCubit<ScheduleSetup?> setup = GenericCubit(null);
  final GenericCubit<ScheduleView?> view = GenericCubit(null);

  String? get teacherId => _draft.teacherId;

  /// [lessonsPerMonth] comes from the chosen plan; when it is not given the
  /// plan is looked up in the catalogue.
  Future<void> load({int? lessonsPerMonth}) async {
    final teacher = _draft.teacherId;
    if (teacher == null) return;
    final now = _clock.nowUtc();
    await setup.load(() async {
      final perMonth =
          lessonsPerMonth ??
          (await _repository.getCatalog())
              .byId(_draft.selection?.planId ?? '')
              ?.lessonsPerMonth;
      if (perMonth == null) throw const Failure('PLAN_NOT_CHOSEN');
      final availability = await _repository.getAvailability(
        teacherId: teacher,
        fromUtc: now,
        toUtc: now.add(const Duration(days: horizonDays)),
      );
      return ScheduleSetup(
        availability: availability,
        lessonsPerMonth: perMonth,
        horizonDays: horizonDays,
      );
    });
    final s = setup.state.data;
    if (s == null) return;
    _draft.learnerZoneId ??= s.availability.learnerZoneId;
    _draft.pattern ??= WeeklyPattern(slots: const [], startDay: _firstDay(s));
    _recompute();
  }

  /// The earliest free day, in the learner's zone.
  DateTime _firstDay(ScheduleSetup s) {
    final from = s.availability.earliest ?? _clock.nowUtc();
    final local = SchedulePlanner.inZone(from, _zone(s));
    return DateTime.utc(local.year, local.month, local.day);
  }

  String _zone(ScheduleSetup s) =>
      _draft.learnerZoneId ?? s.availability.learnerZoneId;

  /// Adds or removes a weekday. The plan decides how many weekdays: more
  /// than that is refused (returns false).
  bool toggleDay(int weekday) {
    final s = setup.state.data;
    final p = _draft.pattern;
    if (s == null || p == null) return false;
    final has = p.slots.any((x) => x.weekday == weekday);
    if (!has && p.slots.length >= s.perWeek) return false;
    _swaps.clear();
    _draft.pattern = p.copyWith(
      slots: has
          ? [
              for (final x in p.slots)
                if (x.weekday != weekday) x,
            ]
          : [
              ...p.slots,
              WeeklySlot(weekday: weekday, minuteOfDay: defaultMinute),
            ],
    );
    _recompute();
    return true;
  }

  void setTime(int weekday, int minuteOfDay) {
    final p = _draft.pattern;
    if (p == null) return;
    _swaps.clear();
    _draft.pattern = p.copyWith(
      slots: [
        for (final x in p.slots)
          if (x.weekday == weekday)
            WeeklySlot(weekday: weekday, minuteOfDay: minuteOfDay)
          else
            x,
      ],
    );
    _recompute();
  }

  void setStart(DateTime day) {
    final p = _draft.pattern;
    if (p == null) return;
    _swaps.clear();
    _draft.pattern = p.copyWith(
      startDay: DateTime.utc(day.year, day.month, day.day),
    );
    _recompute();
  }

  /// The device or the learner changed zone: every date is recomputed.
  void setZone(String zoneId) {
    if (_draft.learnerZoneId == zoneId) return;
    _swaps.clear();
    _draft.learnerZoneId = zoneId;
    _recompute();
  }

  /// Moves one date to a free time, without touching the pattern.
  void swap(int index, DateTime newStartUtc) {
    final v = view.state.data;
    if (v == null) return;
    for (final l in v.lessons) {
      if (l.index == index) {
        _swaps[_originalOf(l.startUtc)] = newStartUtc.toUtc();
      }
    }
    _recompute();
  }

  DateTime _originalOf(DateTime current) {
    for (final e in _swaps.entries) {
      if (e.value == current) return e.key;
    }
    return current;
  }

  /// All weekdays picked, every date free: the learner may go on.
  bool get canContinue {
    final s = setup.state.data;
    final v = view.state.data;
    return s != null &&
        v != null &&
        v.pattern.slots.length == s.perWeek &&
        v.lessons.length == s.lessonsPerMonth &&
        v.check.isClear;
  }

  /// Keeps the dates for the review step.
  void save() {
    final v = view.state.data;
    if (v == null) return;
    _draft.lessons = v.lessons;
  }

  void _recompute() {
    final s = setup.state.data;
    final p = _draft.pattern;
    if (s == null || p == null) return;
    final zone = _zone(s);
    final teacherZone = s.availability.teacherZoneId;
    var lessons = SchedulePlanner.expand(
      pattern: p,
      lessons: p.slots.length == s.perWeek ? s.lessonsPerMonth : 0,
      learnerZoneId: zone,
      teacherZoneId: teacherZone,
    );
    for (final e in _swaps.entries) {
      for (final l in lessons) {
        if (l.startUtc == e.key) {
          lessons = SchedulePlanner.swap(
            lessons: lessons,
            index: l.index,
            newStartUtc: e.value,
            learnerZoneId: zone,
            teacherZoneId: teacherZone,
          );
          break;
        }
      }
    }
    view.onUpdateData(
      ScheduleView(
        pattern: p,
        lessons: lessons,
        check: SchedulePlanner.check(
          lessons: lessons,
          freeSlots: s.availability.freeSlots,
        ),
        learnerZoneId: zone,
      ),
    );
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    setup.close();
    view.close();
  }
}
