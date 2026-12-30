import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../../core/common/idempotency_key.dart';
import '../../../../core/common/models/failure.dart';
import '../../domain/entities/support_entities.dart';
import '../../domain/repositories/support_repository.dart';

/// The help centre: questions and, for an adult, their tickets (USYD-763).
class SupportViewModel {
  SupportViewModel({required SupportRepository repository})
    : _repository = repository;

  final SupportRepository _repository;

  final GenericCubit<List<FaqItem>?> faq = GenericCubit(null);
  final GenericCubit<List<SupportTicket>?> tickets = GenericCubit(null);

  Future<void> loadFaq() => faq.load(_repository.getFaq);

  Future<void> loadTickets() => tickets.load(_repository.getTickets);

  void dispose() {
    faq.close();
    tickets.close();
  }
}

/// One ticket thread, or a new ticket. A retry of the same text reuses its
/// key, so nothing is sent twice.
class TicketViewModel {
  TicketViewModel({required SupportRepository repository})
    : _repository = repository;

  final SupportRepository _repository;
  bool _isDisposed = false;
  String _key = newIdempotencyKey();
  String? _keyFor;

  final GenericCubit<SupportTicket?> ticket = GenericCubit(null);
  final GenericCubit<bool> sending = GenericCubit(false);

  Future<void> load(String id) => ticket.load(() => _repository.getTicket(id));

  Future<SupportTicket?> _send(
    String decision,
    Future<SupportTicket> Function(String key) call,
  ) async {
    if (sending.state.data) return null;
    if (_keyFor != decision) {
      _key = newIdempotencyKey();
      _keyFor = decision;
    }
    sending.onUpdateData(true);
    try {
      final result = await call(_key);
      _keyFor = null;
      return result;
    } on Failure {
      return null;
    } finally {
      if (!_isDisposed) sending.onUpdateData(false);
    }
  }

  /// The new ticket, or null when it was not sent.
  Future<SupportTicket?> create(
    SupportCategory category,
    String subject,
    String message,
  ) => _send(
    '${category.name}|$subject|$message',
    (key) => _repository.create(
      category: category,
      subject: subject,
      message: message,
      idempotencyKey: key,
    ),
  );

  /// False when it was not sent.
  Future<bool> reply(String id, String message) async {
    final result = await _send(
      '$id|$message',
      (key) => _repository.reply(
        ticketId: id,
        message: message,
        idempotencyKey: key,
      ),
    );
    if (result == null || _isDisposed) return false;
    ticket.onUpdateData(result);
    return true;
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    ticket.close();
    sending.close();
  }
}
