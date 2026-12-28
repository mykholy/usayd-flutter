import '../../core/common/models/failure.dart';
import '../../features/consultation/data/datasources/teacher_consultation_remote_data_source.dart';
import '../../features/consultation/domain/entities/consultation_entities.dart';
import '../../features/consultation/domain/entities/consultation_request.dart';
import 'fixture_consultation_data_source.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// SAMPLE teacher side (dev flavor only): one seeded request, plus whatever
/// the sample learner has paid for in this run.
class FixtureTeacherConsultationDataSource
    implements TeacherConsultationRemoteDataSource {
  FixtureTeacherConsultationDataSource(
    this.scenario,
    this.time,
    this.learnerSide,
  );

  final FixtureScenario scenario;
  final FixtureTime time;
  final FixtureConsultationDataSource learnerSide;

  static const sampleId = 'consultation-sample';
  static const _zone = 'Africa/Cairo';

  /// The signed-in sample teacher: bookings with others are not theirs.
  static const teacherId = 'teacher-1';

  /// The seeded request's state.
  ConsultationStatus sample = ConsultationStatus.awaitingTeacher;

  /// Tests: whether the server asks the teacher to answer (F5).
  bool asksTeacher = true;

  final _keys = <String>{};

  /// Tests: how often the requests were read.
  var reads = 0;

  ConsultationRequest _request(
    String id,
    DateTime startUtc,
    int minutes,
    ConsultationStatus status,
    String? question,
  ) => ConsultationRequest(
    id: id,
    learnerFirstName: 'يوسف',
    startUtc: startUtc,
    minutes: minutes,
    status: status,
    teacherZoneId: _zone,
    question: question,
    needsDecision: asksTeacher && status == ConsultationStatus.awaitingTeacher,
  );

  @override
  Future<List<ConsultationRequest>> requests() {
    reads++;
    return scenario.run(
      () => [
        for (final c in learnerSide.bookingsFor(teacherId).reversed)
          if (c.status.isUpcoming)
            _request(c.id, c.startUtc, c.minutes, c.status, c.question),
        if (sample.isUpcoming)
          _request(
            sampleId,
            time.dayUtc(2, 15),
            30,
            sample,
            'سؤال تجريبي عن صلاة المسافر.',
          ),
      ],
      empty: () => const [],
    );
  }

  @override
  Future<void> accept({required String id, required String idempotencyKey}) =>
      _decide(id, idempotencyKey, ConsultationStatus.confirmed);

  @override
  Future<void> decline({required String id, required String idempotencyKey}) =>
      _decide(id, idempotencyKey, ConsultationStatus.declined);

  Future<void> _decide(String id, String key, ConsultationStatus to) =>
      scenario.run<void>(() {
        if (_keys.contains(key)) return;
        final current = id == sampleId
            ? sample
            : learnerSide
                  .bookingsFor(teacherId)
                  .where((c) => c.id == id)
                  .map((c) => c.status)
                  .firstOrNull;
        if (current == null) throw const Failure.forbidden();
        if (current != ConsultationStatus.awaitingTeacher) {
          throw const Failure(
            'ALREADY_DECIDED',
            code: 409,
            kind: FailureKind.conflict,
          );
        }
        id == sampleId ? sample = to : learnerSide.move(id, to);
        _keys.add(key);
      });
}
