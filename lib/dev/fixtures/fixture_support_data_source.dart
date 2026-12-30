import '../../core/common/models/failure.dart';
import '../../core/contracts/api_contract.dart';
import '../../features/support/data/datasources/support_remote_data_source.dart';
import '../../features/support/domain/entities/support_entities.dart';
import 'fixture_scenario.dart';
import 'fixture_time.dart';

const _answer = LocalizedText(
  ar: 'نص تجريبي: سيظهر الرد المعتمد هنا.',
  en: 'Sample text: the approved answer will appear here.',
);

/// SAMPLE help (dev flavor only). The real answers are the owner's.
class FixtureSupportDataSource implements SupportRemoteDataSource {
  FixtureSupportDataSource(this.scenario, this.time);

  final FixtureScenario scenario;
  final FixtureTime time;

  final createKeys = <String>[];
  final replyKeys = <String>[];
  final _byKey = <String, SupportTicket>{};

  late final _tickets = <SupportTicket>[
    SupportTicket(
      id: 'ticket-1',
      category: SupportCategory.technical,
      subject: 'الصوت لا يعمل في الحصة',
      status: TicketStatus.waitingForYou,
      updatedUtc: time.dayUtc(-1, 10),
      messages: [
        TicketMessage(text: 'لا يسمعني المعلم.', sentUtc: time.dayUtc(-1, 8)),
        TicketMessage(
          text: 'رسالة تجريبية: هل سمحت للتطبيق باستخدام الميكروفون؟',
          sentUtc: time.dayUtc(-1, 10),
          fromSupport: true,
        ),
      ],
    ),
  ];

  static const _faq = [
    FaqItem(
      id: 'f1',
      category: SupportCategory.lessons,
      question: LocalizedText(
        ar: 'كيف أغيّر موعد حصة؟',
        en: 'How do I move a lesson?',
      ),
      answer: _answer,
    ),
    FaqItem(
      id: 'f2',
      category: SupportCategory.payments,
      question: LocalizedText(
        ar: 'أين أجد فواتيري؟',
        en: 'Where are my invoices?',
      ),
      answer: _answer,
    ),
    FaqItem(
      id: 'f3',
      category: SupportCategory.technical,
      question: LocalizedText(
        ar: 'الصوت لا يعمل، ماذا أفعل؟',
        en: 'The sound does not work. What can I do?',
      ),
      answer: _answer,
    ),
    FaqItem(
      id: 'f4',
      category: SupportCategory.account,
      question: LocalizedText(
        ar: 'كيف أغيّر لغة التطبيق؟',
        en: 'How do I change the language?',
      ),
      answer: _answer,
    ),
    FaqItem(
      id: 'f5',
      category: SupportCategory.kids,
      question: LocalizedText(
        ar: 'ما هو وضع الأطفال؟',
        en: 'What is Kids mode?',
      ),
      answer: _answer,
    ),
  ];

  @override
  Future<List<FaqItem>> getFaq() =>
      scenario.run(() => _faq, empty: () => const []);

  @override
  Future<List<SupportTicket>> getTickets() =>
      scenario.run(() => List.of(_tickets), empty: () => const []);

  SupportTicket _find(String id) => _tickets.firstWhere(
    (t) => t.id == id,
    orElse: () => throw const Failure('TICKET_NOT_FOUND', code: 404),
  );

  @override
  Future<SupportTicket> getTicket(String id) => scenario.run(() => _find(id));

  @override
  Future<SupportTicket> create({
    required SupportCategory category,
    required String subject,
    required String message,
    required String idempotencyKey,
  }) {
    createKeys.add(idempotencyKey);
    return scenario.run(() {
      final done = _byKey[idempotencyKey];
      if (done != null) return done;
      final ticket = SupportTicket(
        id: 'ticket-${_tickets.length + 1}',
        category: category,
        subject: subject,
        status: TicketStatus.open,
        updatedUtc: time.clock.nowUtc(),
        messages: [TicketMessage(text: message, sentUtc: time.clock.nowUtc())],
      );
      _tickets.insert(0, ticket);
      return _byKey[idempotencyKey] = ticket;
    });
  }

  @override
  Future<SupportTicket> reply({
    required String ticketId,
    required String message,
    required String idempotencyKey,
  }) {
    replyKeys.add(idempotencyKey);
    return scenario.run(() {
      final done = _byKey[idempotencyKey];
      if (done != null) return done;
      final old = _find(ticketId);
      final next = SupportTicket(
        id: old.id,
        category: old.category,
        subject: old.subject,
        status: TicketStatus.open,
        updatedUtc: time.clock.nowUtc(),
        messages: [
          ...old.messages,
          TicketMessage(text: message, sentUtc: time.clock.nowUtc()),
        ],
      );
      _tickets[_tickets.indexOf(old)] = next;
      return _byKey[idempotencyKey] = next;
    });
  }
}
