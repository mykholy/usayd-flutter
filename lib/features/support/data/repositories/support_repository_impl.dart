import '../../domain/entities/support_entities.dart';
import '../../domain/repositories/support_repository.dart';
import '../datasources/support_remote_data_source.dart';

class SupportRepositoryImpl implements SupportRepository {
  const SupportRepositoryImpl(this._remote);

  final SupportRemoteDataSource _remote;

  @override
  Future<List<FaqItem>> getFaq() => _remote.getFaq();

  @override
  Future<List<SupportTicket>> getTickets() => _remote.getTickets();

  @override
  Future<SupportTicket> getTicket(String id) => _remote.getTicket(id);

  @override
  Future<SupportTicket> create({
    required SupportCategory category,
    required String subject,
    required String message,
    required String idempotencyKey,
  }) => _remote.create(
    category: category,
    subject: subject,
    message: message,
    idempotencyKey: idempotencyKey,
  );

  @override
  Future<SupportTicket> reply({
    required String ticketId,
    required String message,
    required String idempotencyKey,
  }) => _remote.reply(
    ticketId: ticketId,
    message: message,
    idempotencyKey: idempotencyKey,
  );
}
