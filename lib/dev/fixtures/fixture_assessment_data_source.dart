import '../../core/common/models/failure.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/assessment/data/assessment_data.dart';
import '../../features/assessment/domain/assessment_entities.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// SAMPLE free assessment. The dev menu's “empty” state plays no free time.
class FixtureAssessmentDataSource implements AssessmentRemoteDataSource {
  FixtureAssessmentDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  /// Tests: what the next booking fails with.
  String? failNext;

  /// Tests and dev: set to play the teacher having sent the result.
  AssessmentResult? result;

  AssessmentBooking? booking;
  int waitlisted = 0;
  final keys = <String>[];

  static const sampleResult = AssessmentResult(
    level: LocalizedText(ar: 'مبتدئ', en: 'Beginner'),
    track: LocalizedText(ar: 'التجويد الأساسي', en: 'Tajweed basics'),
    planId: 'plan-steady',
    teacherId: 't1',
    teacherName: 'Sample teacher',
  );

  static const form = AssessmentForm(
    levels: [
      AssessmentChoice('new', LocalizedText(ar: 'مبتدئ', en: 'Beginner')),
      AssessmentChoice('some', LocalizedText(ar: 'متوسط', en: 'Intermediate')),
    ],
    languages: [
      AssessmentChoice('ar', LocalizedText(ar: 'العربية', en: 'Arabic')),
      AssessmentChoice('en', LocalizedText(ar: 'الإنجليزية', en: 'English')),
    ],
    contact: 's•••@example.com',
    learnerZoneId: 'Asia/Riyadh',
    minutes: 30,
  );

  @override
  Future<AssessmentStatus> getStatus() => scenario.run(() {
    if (result case final r?) return AssessmentDone(r);
    if (booking case final b?) return AssessmentBooked(b);
    return const AssessmentAvailable(form);
  }, empty: () => const AssessmentAvailable(form));

  @override
  Future<List<AssessmentSlot>> getSlots({
    required AssessmentAnswers answers,
    String? teacherId,
  }) => scenario.run(
    () => [
      for (var d = 1; d <= 3; d++)
        for (final h in const [13, 16])
          AssessmentSlot(
            id: 'a-$d-$h',
            startUtc: time.dayUtc(d, h),
            teacherZoneId: 'Africa/Cairo',
            full: d == 1 && h == 13,
          ),
    ],
    empty: () => <AssessmentSlot>[],
  );

  @override
  Future<void> joinWaitlist(AssessmentAnswers answers) =>
      scenario.run<void>(() => waitlisted++, empty: () => waitlisted++);

  @override
  Future<AssessmentBooking> book({
    required AssessmentAnswers answers,
    required String slotId,
    required String idempotencyKey,
  }) => scenario.run(() {
    keys.add(idempotencyKey);
    final fail = failNext;
    failNext = null;
    if (fail != null) throw Failure(fail);
    final parts = slotId.split('-');
    return booking ??= AssessmentBooking(
      id: 'sample-assessment',
      startUtc: time.dayUtc(int.parse(parts[1]), int.parse(parts[2])),
      minutes: form.minutes,
      teacherName: 'Sample teacher',
      learnerZoneId: form.learnerZoneId,
    );
  });
}
