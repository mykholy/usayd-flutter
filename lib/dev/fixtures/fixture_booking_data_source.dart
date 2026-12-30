import '../../core/common/models/failure.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/booking/data/datasources/booking_remote_data_source.dart';
import '../../features/booking/domain/entities/booking_entities.dart';
import '../../features/today/domain/entities/today_entities.dart';
import 'fixture_home_catalog.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// SAMPLE next free times: teacher-3 only after this week, teacher-4 none.
Map<String, DateTime> sampleNextSlots(FixtureTime time) => {
  'teacher-1': time.dayUtc(1, 17),
  'teacher-2': time.dayUtc(2, 14),
  'teacher-3': time.dayUtc(10, 16),
};

/// SAMPLE plan questions. The real answers are the owner's.
const samplePlanQuestions = [
  PlanQuestion(
    question: LocalizedText(
      ar: 'هل يمكنني تغيير باقتي؟',
      en: 'Can I change my plan?',
    ),
    answer: LocalizedText(
      ar: 'نص تجريبي: سيظهر الرد المعتمد هنا.',
      en: 'Sample text: the approved answer will appear here.',
    ),
  ),
  PlanQuestion(
    question: LocalizedText(
      ar: 'ماذا يحدث للحصص غير المستخدمة؟',
      en: 'What happens to unused lessons?',
    ),
    answer: LocalizedText(
      ar: 'نص تجريبي: سيظهر الرد المعتمد هنا.',
      en: 'Sample text: the approved answer will appear here.',
    ),
  ),
];

/// SAMPLE booking (dev flavor only): the lessons, times and rules are made up.
class FixtureBookingDataSource implements BookingRemoteDataSource {
  FixtureBookingDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  /// Tests set these.
  int credits = 3;
  final takenSlots = <DateTime>{};

  final keys = <String>[];
  final _byKey = <String, BookedLesson>{};

  static const _types = [
    LessonType(
      id: 'lesson-30',
      title: LocalizedText(ar: 'حصة فردية', en: 'One-to-one lesson'),
      minutes: 30,
    ),
    LessonType(
      id: 'lesson-60',
      title: LocalizedText(ar: 'حصة مطوّلة', en: 'Long lesson'),
      minutes: 60,
      credits: 2,
    ),
  ];

  @override
  Future<BookingOptions> getOptions(String teacherId) => scenario.run(() {
    final teacher = sampleFeaturedTeachers
        .where((t) => t.id == teacherId)
        .firstOrNull;
    if (teacher == null) {
      throw const Failure('TEACHER_NOT_FOUND', code: 404);
    }
    return BookingOptions(
      teacherId: teacherId,
      teacherName: teacher.name,
      learnerZoneId: 'Asia/Riyadh',
      teacherZoneId: 'Africa/Cairo',
      types: _types,
      creditsLeft: credits,
      cancellationNote: const LocalizedText(
        ar: 'نص تجريبي: يمكنك الإلغاء قبل الحصة بيوم دون خصم الرصيد.',
        en:
            'Sample text: cancel a day before the lesson to keep your '
            'credit.',
      ),
    );
  });

  /// Three times a day for a week; the second is full.
  @override
  Future<List<TeacherSlot>> getSlots({
    required String teacherId,
    required String typeId,
    required DateTime fromUtc,
    required DateTime toUtc,
  }) => scenario.run(
    () => [
      for (var day = 0; day < 7; day++)
        for (final hour in const [6, 14, 17])
          TeacherSlot(
            startUtc: time.dayUtc(day, hour),
            full: hour == 14 || takenSlots.contains(time.dayUtc(day, hour)),
          ),
    ],
    empty: () => const [],
  );

  @override
  Future<BookedLesson> book({
    required String teacherId,
    required String typeId,
    required DateTime startUtc,
    required String idempotencyKey,
  }) {
    keys.add(idempotencyKey);
    return scenario.run(() {
      final done = _byKey[idempotencyKey];
      if (done != null) return done;
      final type = _types.firstWhere((t) => t.id == typeId);
      if (takenSlots.contains(startUtc)) {
        throw const Failure('SLOT_TAKEN', code: 409);
      }
      if (credits < type.credits) {
        throw const Failure('NOT_ENOUGH_CREDITS', code: 409);
      }
      credits -= type.credits;
      takenSlots.add(startUtc);
      return _byKey[idempotencyKey] = BookedLesson(
        bookingId: 'booking-${_byKey.length + 1}',
        startUtc: startUtc,
        minutes: type.minutes,
        creditsLeft: credits,
      );
    });
  }
}
