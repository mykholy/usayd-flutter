import '../../../../core/contracts/api_contract.dart';

/// Kids mission (UX-MOBILE-K02).
class KidsMissionView {
  const KidsMissionView({
    required this.learnerName,
    required this.stars,
    required this.mission,
    required this.week,
    this.lessonAt,
    this.zoneId = 'UTC',
    this.teacherNote,
  });

  final String learnerName;

  @ApiGap('Stars are derived from teacher-approved tasks (D-36).')
  final int stars;

  @ApiGap('Mission comes from the daily plan; no approved operation.')
  final LocalizedText mission;

  /// Saturday → Friday; true = a day the learner read. Never reset.
  final List<bool> week;
  final DateTime? lessonAt;
  final String zoneId;

  @ApiGap('Teacher note is part of the lesson report projection.')
  final LocalizedText? teacherNote;
}

enum KidsStationKind { ayat, surahReview }

enum KidsStationStatus { mastered, current, upcoming }

/// One station on the path.
class KidsStationData {
  const KidsStationData({
    required this.kind,
    required this.status,
    this.fromAyah = 0,
    this.toAyah = 0,
  });

  final KidsStationKind kind;
  final KidsStationStatus status;
  final int fromAyah;
  final int toAyah;
}

/// Kids path (UX-MOBILE-K05) built from get__memory_map.
class KidsPathView {
  const KidsPathView({
    required this.surah,
    required this.stations,
    required this.finishBadge,
  });

  final LocalizedText surah;
  final List<KidsStationData> stations;
  final LocalizedText finishBadge;

  int get done =>
      stations.where((s) => s.status == KidsStationStatus.mastered).length;
}

/// One badge. Catalogue is owner content (D-36).
class KidsBadge {
  const KidsBadge({
    required this.artKey,
    required this.title,
    required this.caption,
    required this.earned,
  });

  /// sunrise · flame · bookOpen · mic · moonStar · crown.
  final String artKey;
  final LocalizedText title;
  final LocalizedText caption;
  final bool earned;
}

/// Kids stars (UX-MOBILE-K08) from get__achievements.
class KidsStarsView {
  const KidsStarsView({required this.stars, this.badges = const []});

  final int stars;
  final List<KidsBadge> badges;

  int get earnedCount => badges.where((b) => b.earned).length;
}
