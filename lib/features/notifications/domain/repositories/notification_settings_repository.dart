import '../../../../core/contracts/api_contract.dart';
import '../entities/notification_settings.dart';

/// Notification preferences (USYD-760). No backend task has these operations
/// yet; both are PROPOSED.
abstract interface class NotificationSettingsRepository {
  @ProposedApi('USYD-760', 'get__api_v1_me_notification_preferences')
  Future<NotificationSettingsForm> load();

  @ProposedApi('USYD-760', 'put__api_v1_me_notification_preferences')
  Future<void> save(
    NotificationSettings settings, {
    required String idempotencyKey,
  });
}
