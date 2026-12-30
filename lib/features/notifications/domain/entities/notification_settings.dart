/// What a learner can switch on or off (USYD-760).
enum NotificationTopic {
  lessonReminders,
  homework,
  teacherMessages,
  reports,
  competitions,
  productNews,
}

/// A daily window with no notifications, in minutes after local midnight, in
/// the learner's time zone. It may run past midnight.
class QuietHours {
  const QuietHours({
    this.enabled = false,
    this.fromMinute = 22 * 60,
    this.toMinute = 7 * 60,
  });

  final bool enabled;
  final int fromMinute;
  final int toMinute;

  bool get endsNextDay => toMinute < fromMinute;

  /// Start and end at the same time is not a window.
  bool get valid => !enabled || fromMinute != toMinute;

  QuietHours copyWith({bool? enabled, int? fromMinute, int? toMinute}) =>
      QuietHours(
        enabled: enabled ?? this.enabled,
        fromMinute: fromMinute ?? this.fromMinute,
        toMinute: toMinute ?? this.toMinute,
      );
}

/// Notification preferences (PROPOSED; the server applies them). Push is the
/// only channel until others are approved.
class NotificationSettings {
  const NotificationSettings({
    required this.topics,
    required this.reminderLeadMinutes,
    this.push = true,
    this.quietHours = const QuietHours(),
  });

  /// The topics switched on.
  final Set<NotificationTopic> topics;

  /// How long before a lesson the reminder arrives.
  final int reminderLeadMinutes;
  final bool push;
  final QuietHours quietHours;

  NotificationSettings toggle(NotificationTopic topic) => copyWith(
    topics: topics.contains(topic)
        ? ({...topics}..remove(topic))
        : {...topics, topic},
  );

  NotificationSettings copyWith({
    Set<NotificationTopic>? topics,
    int? reminderLeadMinutes,
    bool? push,
    QuietHours? quietHours,
  }) => NotificationSettings(
    topics: topics ?? this.topics,
    reminderLeadMinutes: reminderLeadMinutes ?? this.reminderLeadMinutes,
    push: push ?? this.push,
    quietHours: quietHours ?? this.quietHours,
  );
}

/// The settings and the reminder times the server offers.
class NotificationSettingsForm {
  const NotificationSettingsForm({
    required this.settings,
    required this.reminderLeadOptions,
  });

  final NotificationSettings settings;
  final List<int> reminderLeadOptions;
}
