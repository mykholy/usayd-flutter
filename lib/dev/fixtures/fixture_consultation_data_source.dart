import '../../core/common/models/failure.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/consultation/data/datasources/consultation_remote_data_source.dart';
import '../../features/consultation/domain/entities/consultation_entities.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

const _fiqhWorship = LocalizedText(ar: 'فقه العبادات', en: 'Fiqh of worship');
const _fiqhFamily = LocalizedText(
  ar: 'فقه الأسرة والمعاملات',
  en: 'Family and transactions',
);
const _fiqhPurity = LocalizedText(
  ar: 'الطهارة والصلاة',
  en: 'Purity and prayer',
);

/// Durations on offer and their SAMPLE prices (SAR). Not approved prices
/// (owner decision F3, USYD-808).
const _sampleOptions = [
  ConsultationOption(
    minutes: 15,
    price: ConsultationPrice(amountMinor: 4900, currency: 'SAR'),
  ),
  ConsultationOption(
    minutes: 30,
    price: ConsultationPrice(amountMinor: 8900, currency: 'SAR'),
  ),
  ConsultationOption(
    minutes: 45,
    price: ConsultationPrice(amountMinor: 12900, currency: 'SAR'),
  ),
  ConsultationOption(
    minutes: 60,
    price: ConsultationPrice(amountMinor: 15900, currency: 'SAR'),
  ),
];

/// SAMPLE consultation backend (dev flavor only). Fictional teachers; holds
/// and bookings live in memory for the session so “My consultations” shows
/// what was just booked. Production binds the Pending data source instead.
class FixtureConsultationDataSource implements ConsultationRemoteDataSource {
  FixtureConsultationDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  static const _zone = 'Asia/Riyadh';

  final _holds = <String, ConsultationHold>{};
  final _booked = <Consultation>[];
  final _cancelKeys = <String>{};
  final _teacherOf = <String, String>{};
  final _takenByLearner = <String>{};
  var _counter = 0;

  List<ConsultationTeacher> get _teachers => [
    ConsultationTeacher(
      id: 'teacher-1',
      name: 'عبد الرحمن السيد',
      specialties: _fiqhWorship,
      options: _sampleOptions,
      zoneId: 'Africa/Cairo',
      nextFreeAt: _firstSlot('teacher-1'),
    ),
    ConsultationTeacher(
      id: 'teacher-3',
      name: 'خالد عبد العزيز',
      specialties: _fiqhFamily,
      options: _sampleOptions.sublist(1),
      zoneId: 'Africa/Cairo',
      nextFreeAt: _firstSlot('teacher-3'),
    ),
    ConsultationTeacher(
      id: 'teacher-4',
      name: 'هدى المنصوري',
      specialties: _fiqhPurity,
      options: _sampleOptions.sublist(0, 3),
      zoneId: 'Asia/Riyadh',
      nextFreeAt: _firstSlot('teacher-4'),
    ),
  ];

  bool _isTaken(String teacherId, DateTime start) =>
      _takenByLearner.contains('$teacherId@${start.toIso8601String()}') ||
      (teacherId.codeUnits.fold<int>(0, (a, b) => a + b) +
                  start.hour * 3 +
                  start.day) %
              5 ==
          0;

  DateTime? _firstSlot(String teacherId) {
    for (var d = 0; d < 14; d++) {
      for (final h in _hours) {
        final s = time.dayUtc(d, h);
        if (s.isAfter(time.clock.nowUtc()) && !_isTaken(teacherId, s)) {
          return s;
        }
      }
    }
    return null;
  }

  /// 07:00–18:00 UTC on the hour and half hour (10:00–21:30 in Riyadh).
  static const _hours = [7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18];

  @override
  Future<ConsultationCatalog> listTeachers() => scenario.run(
    () => ConsultationCatalog(teachers: _teachers, learnerZoneId: _zone),
    empty: () => const ConsultationCatalog(teachers: [], learnerZoneId: _zone),
  );

  @override
  Future<List<ConsultationSlot>> listSlots({
    required String teacherId,
    required int minutes,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => scenario.run(() {
    final now = time.clock.nowUtc();
    final out = <ConsultationSlot>[];
    for (var d = 0; d < 14; d++) {
      for (final h in _hours) {
        for (final m in const [0, 30]) {
          final s = time.dayUtc(d, h).add(Duration(minutes: m));
          if (s.isBefore(fromUtc) || !s.isBefore(toUtc)) continue;
          if (!s.isAfter(now)) continue;
          out.add(
            ConsultationSlot(
              startUtc: s,
              taken: _isTaken(teacherId, s) && m == 0,
            ),
          );
        }
      }
    }
    return out;
  });

  @override
  Future<ConsultationHold> hold({
    required String teacherId,
    required int minutes,
    required DateTime startUtc,
    String? question,
  }) => scenario.run(() {
    if (_isTaken(teacherId, startUtc) && startUtc.minute == 0) {
      throw const Failure('SLOT_TAKEN', code: 409);
    }
    final teacher = _teachers.firstWhere((t) => t.id == teacherId);
    final option = teacher.options.firstWhere((o) => o.minutes == minutes);
    final hold = ConsultationHold(
      id: 'hold-${++_counter}',
      teacher: teacher,
      startUtc: startUtc,
      minutes: minutes,
      price: option.price,
      expiresAtUtc: time.clock.nowUtc().add(const Duration(minutes: 10)),
      learnerZoneId: _zone,
      question: question,
    );
    _holds[hold.id] = hold;
    return hold;
  });

  @override
  Future<Consultation> pay(String holdId) => scenario.run(() {
    final hold = _holds[holdId];
    if (hold == null) throw const Failure.forbidden();
    if (!hold.expiresAtUtc.isAfter(time.clock.nowUtc())) {
      throw const Failure('HOLD_EXPIRED', code: 410);
    }
    _holds.remove(holdId);
    _takenByLearner.add(
      '${hold.teacher.id}@${hold.startUtc.toIso8601String()}',
    );
    final booking = Consultation(
      id: 'consultation-${++_counter}',
      teacherName: hold.teacher.name,
      startUtc: hold.startUtc,
      minutes: hold.minutes,
      price: hold.price,
      status: ConsultationStatus.awaitingTeacher,
      learnerZoneId: hold.learnerZoneId,
      question: hold.question,
      canCancel: true,
    );
    _booked.add(booking);
    _teacherOf[booking.id] = hold.teacher.id;
    return booking;
  });

  @override
  Future<List<Consultation>> mine() => scenario.run(
    () => List.unmodifiable(_booked.reversed),
    empty: () => const [],
  );

  @override
  Future<void> cancel({
    required String consultationId,
    required String idempotencyKey,
  }) => scenario.run<void>(() {
    if (_cancelKeys.contains(idempotencyKey)) return;
    final i = _booked.indexWhere((c) => c.id == consultationId);
    if (i < 0) throw const Failure.forbidden();
    if (!_booked[i].canCancel) {
      throw const Failure(
        'NOT_CANCELLABLE',
        code: 409,
        kind: FailureKind.conflict,
      );
    }
    move(consultationId, ConsultationStatus.cancelled);
    _cancelKeys.add(idempotencyKey);
  });

  /// One teacher's paid bookings: the teacher's side reads the same store.
  List<Consultation> bookingsFor(String teacherId) => [
    for (final c in _booked)
      if (_teacherOf[c.id] == teacherId) c,
  ];

  /// Sample server and tests: what happens to a booking later on. Only a
  /// booking still ahead can be cancelled.
  void move(String consultationId, ConsultationStatus status) {
    final i = _booked.indexWhere((c) => c.id == consultationId);
    final c = _booked[i];
    _booked[i] = Consultation(
      id: c.id,
      teacherName: c.teacherName,
      startUtc: c.startUtc,
      minutes: c.minutes,
      price: c.price,
      status: status,
      learnerZoneId: c.learnerZoneId,
      question: c.question,
      canCancel: status.isUpcoming,
    );
  }
}
