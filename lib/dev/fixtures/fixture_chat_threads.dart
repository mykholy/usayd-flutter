import '../../features/chat/domain/entities/chat_entities.dart';
import 'fixture_chat_lines.dart';
import 'fixture_chat_media.dart';

const _english = {'c-khaled', 'c-layla'};

/// Older lines, cycled: (learner, teacher).
const _fillerAr = [
  ('راجعت الورد اليومي والحمد لله', 'بارك الله فيك، استمر'),
  ('هل يمكن أن نعيد الآية الأخيرة؟', 'ركّز على مخارج الحروف في الحصة القادمة'),
  (
    'سأسجّل التلاوة الليلة إن شاء الله',
    'أحسنت، التلاوة أوضح من الأسبوع الماضي',
  ),
  ('فهمت القاعدة الآن، شكرًا', 'لا تنسَ مراجعة المحفوظ قبل النوم'),
];
const _fillerEn = [
  ('I revised today’s portion.', 'Well done, keep going.'),
  ('Could we repeat the last ayah?', 'Focus on the letters’ exits next time.'),
  ('I will record it tonight.', 'Clearer than last week, masha’Allah.'),
  ('I understand the rule now, thanks.', 'Revise it before you sleep.'),
];

/// The whole sample history of [c], oldest first, ending with its last
/// message. Seq runs 1 … the last message's seq; my messages are read
/// except the last one, which keeps its own status.
List<ChatMessage> sampleThread(
  Conversation c,
  DateTime now, {
  required bool teacher,
}) {
  final last = c.lastMessage;
  if (last == null) return const [];
  final recent = sampleRecentLines[c.id] ?? const <SampleLine>[];
  final older = last.seq - 1 - recent.length;
  final start = recent.isEmpty ? last.sentAt : now.subtract(recent.first.ago);
  final pool = _english.contains(c.id) ? _fillerEn : _fillerAr;
  ChatMessage make(
    int seq,
    DateTime at,
    bool mine,
    MessageKind kind,
    String text, {
    Duration? duration,
    SampleLine? line,
    MessageQuote? quote,
  }) => ChatMessage(
    id: '${c.id}-m$seq',
    conversationId: c.id,
    mine: mine,
    kind: kind,
    sentAt: at,
    seq: seq,
    text: text,
    duration: duration,
    status: DeliveryStatus.read,
    quote: quote,
    reactions: line?.reactions ?? const {},
    myReaction: line?.myReaction,
    editedAt: line?.edited ?? false ? at.add(const Duration(minutes: 2)) : null,
    body: sampleBody(
      kind,
      seq,
      given: line?.body,
      at: at,
      dueAfter: line?.dueAfter,
    ),
  );
  // Three messages a day, 22 hours apart, going back from the recent part.
  ChatMessage filler(int seq) {
    final fromNewest = older - seq;
    final mine = seq.isEven;
    final (learner, teacherLine) = pool[seq % pool.length];
    final at = start
        .subtract(Duration(hours: 22 * (fromNewest ~/ 3 + 1)))
        .add(Duration(minutes: 5 * (2 - fromNewest % 3)));
    return make(
      seq,
      at,
      mine,
      MessageKind.text,
      mine == teacher ? teacherLine : learner,
    );
  }

  final lines = <ChatMessage>[];
  for (final (i, line) in recent.indexed) {
    final quoted = line.quoteOf;
    lines.add(
      make(
        older + 1 + i,
        now.subtract(line.ago),
        line.mine,
        line.kind,
        line.text,
        duration: line.duration,
        line: line,
        quote: quoted == null ? null : MessageQuote.of(lines[quoted]),
      ),
    );
  }
  return [for (var seq = 1; seq <= older; seq++) filler(seq), ...lines, last];
}

/// What the simulated peer answers to my [n]th message in [conversationId].
String sampleReply(String conversationId, int n, {required bool teacher}) {
  final english = _english.contains(conversationId);
  final replies = switch ((teacher, english)) {
    (false, false) => const [
      'بارك الله فيك، سأراجعها وأرد عليك',
      'ممتاز، نكمل في الحصة إن شاء الله',
    ],
    (false, true) => const [
      'Thanks! I’ll check it and get back to you.',
      'Great, let’s continue in the lesson.',
    ],
    (true, false) => const ['حاضر يا أستاذ، جزاك الله خيرًا', 'إن شاء الله'],
    (true, true) => const ['Okay, thank you teacher!', 'Will do!'],
  };
  return replies[n % replies.length];
}
