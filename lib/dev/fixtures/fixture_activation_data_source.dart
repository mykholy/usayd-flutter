import '../../core/contracts/api_contract.dart';
import '../../features/subscription/data/datasources/activation_remote_data_source.dart';
import '../../features/subscription/domain/entities/activation_entities.dart';
import '../../features/subscription/domain/entities/renewal_entities.dart';
import '../../features/subscription/domain/entities/subscription_entities.dart';
import '../../features/subscription/domain/repositories/lesson_calendar.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

/// SAMPLE activation backend (dev flavor only). Not approved data (D2, O-02
/// are undecided): the plan, the dates and which times were lost are made up
/// here and written, not computed.
class FixtureActivationDataSource implements ActivationRemoteDataSource {
  FixtureActivationDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  /// What the server settles on.
  ActivationOutcome outcome = ActivationOutcome.booked;

  /// Reads that still say “processing” before the server settles.
  int processingReads = 0;

  /// Whether auto-renew is on for the new plan.
  bool autoRenew = true;

  @override
  Future<Activation> getActivation() => scenario.run(() {
    if (processingReads > 0) {
      processingReads--;
      return const Activation(outcome: ActivationOutcome.processing);
    }
    return _settled();
  });

  Activation _settled() {
    final booked = outcome == ActivationOutcome.partial ? 5 : 8;
    return Activation(
      outcome: outcome,
      planName: const LocalizedText(ar: 'باقة منتظم', en: 'Steady plan'),
      term: PlanTerm.monthly,
      renewsUtc: autoRenew ? time.dayUtc(30, 9) : null,
      endsUtc: autoRenew ? null : time.dayUtc(30, 9),
      autoRenew: autoRenew,
      creditsAdded: 8,
      paymentId: 'p1',
      toBook: switch (outcome) {
        ActivationOutcome.partial => 3,
        ActivationOutcome.creditsFirst => 8,
        _ => 0,
      },
      lessons: outcome == ActivationOutcome.creditsFirst
          ? const []
          : [
              for (var i = 0; i < booked; i++)
                BookedLesson(
                  id: 'bl-${i + 1}',
                  startUtc: time.dayUtc(2 + i * 3, 16),
                  teacherName: 'Ustadh Khalid',
                  minutes: 45,
                ),
            ],
      bookOffer: outcome == ActivationOutcome.booked
          ? null
          : const ResubscribeOffer(
              selection: SubscribeSelection(
                planId: 'plan-steady',
                term: PlanTerm.monthly,
              ),
              teacherId: 'teacher-1',
              teacherName: 'Ustadh Khalid',
              learnerZoneId: 'Asia/Riyadh',
              patternFree: false,
            ),
    );
  }
}

/// SAMPLE calendar (dev flavor only): remembers what was added, and whether
/// the learner allowed it.
class FixtureLessonCalendar implements LessonCalendar {
  /// False: the learner says no.
  bool allowed = true;

  /// True: the calendar itself fails.
  bool broken = false;

  final added = <String>{};
  var settingsOpened = 0;

  @override
  Future<CalendarOutcome> add(List<CalendarEntry> entries) async {
    if (!allowed) return CalendarOutcome.denied;
    if (broken) return CalendarOutcome.failed;
    added.addAll(entries.map((e) => e.lessonId));
    return CalendarOutcome.added;
  }

  @override
  Future<bool> openSettings() async {
    settingsOpened++;
    return true;
  }
}
