import '../../../../core/contracts/api_contract.dart';
import '../../../../core/contracts/learning_models.dart';
import '../../../../core/contracts/shared_views.dart';

/// Kind of a wird task.
enum WirdTaskKind { review, memorize }

/// One task of today's wird (surah name + ayah range reference only —
/// never Quran text).
class WirdTask {
  const WirdTask({
    required this.surah,
    required this.fromAyah,
    required this.toAyah,
    required this.kind,
    this.minutes,
    this.progress,
  });

  final LocalizedText surah;
  final int fromAyah;
  final int toAyah;
  final WirdTaskKind kind;
  final int? minutes;

  /// 0…1 when the task is partly done.
  final double? progress;
}

/// A monthly price from the market's approved price book: integer minor
/// units + ISO 4217 code + exponent (never floating point, never computed
/// on the client). Tax included where applicable.
class PlanPrice {
  const PlanPrice({
    required this.amountMinor,
    required this.currency,
    this.exponent = 2,
  });

  final int amountMinor;
  final String currency;
  final int exponent;
}

/// A subscription plan (UX-MOBILE-015 / 018). Without an approved [price]
/// the UI renders the `pricing.plan_price` slot (“Prices coming soon”).
class PlanOffer {
  const PlanOffer({
    required this.id,
    required this.name,
    required this.lessonsPerMonth,
    required this.minutesPerLesson,
    this.price,
    this.isCurrent = false,
    this.lessonsUsed,
    this.renewsOn,
  });

  final String id;
  final LocalizedText name;
  final int lessonsPerMonth;
  final int minutesPerLesson;

  @ApiGap('Approved price book per market is not exposed to the app yet.')
  final PlanPrice? price;

  /// The learner's active plan (“Your plan”).
  final bool isCurrent;

  /// Current plan only: lessons used this month (UX-MOBILE-018 “3 of 8”).
  @ApiGap('Subscription usage is not in an approved operation yet.')
  final int? lessonsUsed;

  /// Current plan only: next renewal (UTC).
  @ApiGap('Subscription renewal is not in an approved operation yet.')
  final DateTime? renewsOn;
}

/// A common question about the plans (USYD-761). The text is the server's.
class PlanQuestion {
  const PlanQuestion({required this.question, required this.answer});

  final LocalizedText question;
  final LocalizedText answer;
}

/// Who a teacher teaches (UX-MOBILE-016 “Teaches: …”).
enum TeacherAudience { children, adults, all }

enum TeacherGender { female, male }

/// Specialties the list can be filtered by (USYD-761).
enum TeacherSpecialty { tajweed, hifz, ijazah }

/// A teacher chosen by academic supervision (UX-MOBILE-016). No ratings or
/// learner counts by design. Without an approved [photoUrl] the UI shows a
/// painted placeholder.
class FeaturedTeacher {
  const FeaturedTeacher({
    required this.id,
    required this.name,
    required this.specialties,
    required this.languages,
    required this.audience,
    this.bio,
    this.photoUrl,
    this.verified = true,
    this.ijazahTrack = false,
    this.headline,
    this.riwayah,
    this.lessonMinutes,
    this.approach,
    this.specialtyTags = const [],
    this.ijazahDetail,
    this.safeguardingDone = true,
    this.gender,
    this.specialtyKeys = const {},
    this.languageCodes = const [],
  });

  @ApiGap('Teacher filters are not in an approved operation yet (USYD-346).')
  final TeacherGender? gender;
  final Set<TeacherSpecialty> specialtyKeys;
  final List<String> languageCodes;

  /// Profile headline (“Quran teacher · Tajweed and memorization”).
  @ApiGap('Teacher profile projection is not in an approved operation yet.')
  final LocalizedText? headline;

  /// Riwayah taught (“Hafs ʿan ʿĀṣim”).
  final LocalizedText? riwayah;

  /// Standard lesson length in minutes.
  final int? lessonMinutes;

  /// Teaching approach written by the teacher, reviewed by the academy.
  final LocalizedText? approach;

  /// Specialty tags (UX-MOBILE-017 chips).
  final List<LocalizedText> specialtyTags;

  /// Ijazah issuer/chain/date once verified (owner content).
  final LocalizedText? ijazahDetail;

  /// Safeguarding check completed.
  final bool safeguardingDone;

  final String id;
  final String name;
  final LocalizedText specialties;
  final LocalizedText languages;
  final TeacherAudience audience;

  /// Short approved bio (owner content).
  final LocalizedText? bio;

  /// Approved teacher photo (owner content); `null` until approved.
  final String? photoUrl;

  /// Credentials and safeguarding checks verified.
  final bool verified;
  final bool ijazahTrack;
}

/// Today (UX-MOBILE-002 / S02).
class TodayView {
  const TodayView({
    required this.learnerName,
    required this.summary,
    this.nextLesson,
    this.startHere,
    this.wird = const [],
    this.suggestion,
    this.plans = const [],
    this.planQuestions = const [],
    this.featuredTeachers = const [],
    this.nextSlots = const {},
    this.zoneId,
  });

  /// From the signed-in profile.
  final String learnerName;
  final LearningSummary summary;
  final LessonEntry? nextLesson;

  @ApiGap('No approved operation returns the daily plan tasks.')
  final WirdTask? startHere;

  @ApiGap('No approved operation returns the daily plan tasks.')
  final List<WirdTask> wird;
  final RecommendationView? suggestion;

  @ApiGap('No approved operation returns the market plan catalogue.')
  final List<PlanOffer> plans;

  @ApiGap('No approved operation returns supervision-featured teachers.')
  final List<FeaturedTeacher> featuredTeachers;

  @ApiGap('Plan questions are not in an approved operation yet.')
  final List<PlanQuestion> planQuestions;

  /// Each teacher's next free time, by teacher id.
  @ApiGap('Availability is not in an approved operation yet (USYD-347).')
  final Map<String, DateTime> nextSlots;

  /// The learner's IANA zone, for [nextSlots].
  final String? zoneId;

  /// The learner's active plan, if the catalogue marks one.
  PlanOffer? get currentPlan {
    for (final p in plans) {
      if (p.isCurrent) return p;
    }
    return null;
  }

  bool get isEmpty => nextLesson == null && startHere == null && wird.isEmpty;
}
