import '../../features/notifications/data/datasources/notification_settings_remote_data_source.dart';
import '../../features/notifications/domain/entities/notification_settings.dart';
import 'fixture_scenario.dart';

/// SAMPLE preferences (dev flavor only). The defaults and the reminder times
/// are made up, not product decisions.
class FixtureNotificationSettingsDataSource
    implements NotificationSettingsRemoteDataSource {
  FixtureNotificationSettingsDataSource(this.scenario);

  final FixtureScenario scenario;

  NotificationSettings _saved = const NotificationSettings(
    topics: {
      NotificationTopic.lessonReminders,
      NotificationTopic.homework,
      NotificationTopic.teacherMessages,
      NotificationTopic.reports,
    },
    reminderLeadMinutes: 30,
  );

  /// Tests: every save's key, in order.
  final keys = <String>[];

  @override
  Future<NotificationSettingsForm> load() => scenario.run(
    () => NotificationSettingsForm(
      settings: _saved,
      reminderLeadOptions: const [10, 30, 60],
    ),
  );

  @override
  Future<void> save(
    NotificationSettings settings, {
    required String idempotencyKey,
  }) {
    keys.add(idempotencyKey);
    return scenario.run(() => _saved = settings);
  }
}
