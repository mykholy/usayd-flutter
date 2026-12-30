import '../../../../core/contracts/api_contract.dart';
import '../entities/support_entities.dart';

/// Help and support (USYD-763, UX-PUBLIC-011). Throws `Failure`. Nothing
/// here is approved yet. Screenshot attachments are not part of it: no
/// picker or upload operation is approved.
abstract interface class SupportRepository {
  /// Public: readable while signed out.
  @ProposedApi('USYD-763', 'get__v1_support_faq')
  Future<List<FaqItem>> getFaq();

  @ProposedApi('USYD-388', 'get__v1_support_tickets')
  Future<List<SupportTicket>> getTickets();

  @ProposedApi('USYD-388', 'get__v1_support_tickets_id')
  Future<SupportTicket> getTicket(String id);

  /// The same [idempotencyKey] on a retry never opens two tickets.
  @ProposedApi('USYD-388', 'post__v1_support_tickets')
  Future<SupportTicket> create({
    required SupportCategory category,
    required String subject,
    required String message,
    required String idempotencyKey,
  });

  @ProposedApi('USYD-388', 'post__v1_support_tickets_id_messages')
  Future<SupportTicket> reply({
    required String ticketId,
    required String message,
    required String idempotencyKey,
  });
}
