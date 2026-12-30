import '../../../../core/common/models/failure.dart';
import '../../domain/entities/support_entities.dart';

/// Remote data source for SupportRepository (PROPOSED APIs, USYD-763).
abstract interface class SupportRemoteDataSource {
  Future<List<FaqItem>> getFaq();

  Future<List<SupportTicket>> getTickets();

  Future<SupportTicket> getTicket(String id);

  Future<SupportTicket> create({
    required SupportCategory category,
    required String subject,
    required String message,
    required String idempotencyKey,
  });

  Future<SupportTicket> reply({
    required String ticketId,
    required String message,
    required String idempotencyKey,
  });
}

/// Production binding until the endpoints are approved.
class PendingSupportRemoteDataSource implements SupportRemoteDataSource {
  const PendingSupportRemoteDataSource();

  Never _pending() => throw const Failure('NOT_INTEGRATED');

  @override
  Future<List<FaqItem>> getFaq() async => _pending();

  @override
  Future<List<SupportTicket>> getTickets() async => _pending();

  @override
  Future<SupportTicket> getTicket(String id) async => _pending();

  @override
  Future<SupportTicket> create({
    required SupportCategory category,
    required String subject,
    required String message,
    required String idempotencyKey,
  }) async => _pending();

  @override
  Future<SupportTicket> reply({
    required String ticketId,
    required String message,
    required String idempotencyKey,
  }) async => _pending();
}
