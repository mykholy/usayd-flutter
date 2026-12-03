import '../../../../core/contracts/shared_views.dart';

/// Schedule (UX-MOBILE-004, S04).
class ScheduleView {
  const ScheduleView({
    required this.zoneId,
    this.upcoming = const [],
    this.past = const [],
  });

  /// IANA zone the user displays times in.
  final String zoneId;
  final List<LessonEntry> upcoming;
  final List<LessonEntry> past;
}
