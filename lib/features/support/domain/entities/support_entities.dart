import '../../../../core/contracts/api_contract.dart';

enum SupportCategory { lessons, payments, technical, account, kids }

class FaqItem {
  const FaqItem({
    required this.id,
    required this.category,
    required this.question,
    required this.answer,
  });

  final String id;
  final SupportCategory category;
  final LocalizedText question;
  final LocalizedText answer;
}

enum TicketStatus { open, waitingForYou, solved }

class TicketMessage {
  const TicketMessage({
    required this.text,
    required this.sentUtc,
    this.fromSupport = false,
  });

  final String text;
  final DateTime sentUtc;
  final bool fromSupport;
}

class SupportTicket {
  const SupportTicket({
    required this.id,
    required this.category,
    required this.subject,
    required this.status,
    required this.updatedUtc,
    this.messages = const [],
  });

  final String id;
  final SupportCategory category;
  final String subject;
  final TicketStatus status;
  final DateTime updatedUtc;
  final List<TicketMessage> messages;
}
