import '../../core/contracts/api_contract.dart';
import '../../core/contracts/learning_models.dart';
import '../../features/chat/domain/entities/chat_entities.dart';
import 'fixture_chat_media.dart';
import 'fixture_home_catalog.dart';

/// SAMPLE chat (USYD-765). Fictional people and messages; times are
/// relative to [now] so the inbox always reads “just now … last week”.
/// [lessonAt] is the next lesson with the first teacher (or learner), the
/// same lesson as on Today.
List<Conversation> sampleConversations(
  DateTime now, {
  required bool teacher,
  required DateTime lessonAt,
}) {
  final lesson = ChatLesson(
    booking: Booking(
      id: 'b1',
      learnerId: 'learner-sample',
      teacherId: 'teacher-sample',
      lessonId: 'lesson-b1',
      startAt: lessonAt,
      endAt: lessonAt.add(const Duration(minutes: 45)),
      timezone: 'Asia/Riyadh',
      status: BookingStatus.confirmed,
    ),
    title: const LocalizedText(
      ar: 'تجويد · النون الساكنة والتنوين',
      en: 'Tajweed · Nun sakinah and tanween',
    ),
  );
  ChatMessage msg(
    String conversation,
    int seq,
    Duration ago,
    MessageKind kind, {
    String text = '',
    bool mine = false,
    Duration? duration,
    DeliveryStatus status = DeliveryStatus.read,
  }) => ChatMessage(
    id: '$conversation-m$seq',
    conversationId: conversation,
    mine: mine,
    kind: kind,
    sentAt: now.subtract(ago),
    seq: seq,
    text: text,
    duration: duration,
    status: mine ? status : DeliveryStatus.read,
    body: sampleBody(kind, seq),
  );

  if (teacher) {
    return [
      Conversation(
        id: 'c-yousef',
        peer: const ChatPerson(id: 'learner-sample', name: sampleLearnerName),
        nextLesson: lesson,
        pinned: true,
        unread: 1,
        presence: const Presence(online: true),
        lastMessage: msg(
          'c-yousef',
          18,
          const Duration(minutes: 9),
          MessageKind.recitation,
          text: 'الملك ١–١٠',
          duration: const Duration(minutes: 1, seconds: 24),
        ),
      ),
      Conversation(
        id: 'c-omar',
        peer: const ChatPerson(id: 'learner-omar', name: 'عمر حسن'),
        presence: Presence(lastSeenAt: now.subtract(const Duration(hours: 2))),
        lastMessage: msg(
          'c-omar',
          7,
          const Duration(hours: 3),
          MessageKind.homework,
          text: 'مراجعة جزء عمّ: النبأ والنازعات',
          mine: true,
          status: DeliveryStatus.delivered,
        ),
      ),
      Conversation(
        id: 'c-layla',
        peer: const ChatPerson(id: 'learner-layla', name: 'ليلى إبراهيم'),
        lastMessage: msg(
          'c-layla',
          31,
          const Duration(days: 1, hours: 2),
          MessageKind.text,
          text: 'Thank you, teacher! See you on Sunday.',
        ),
      ),
    ];
  }
  return [
    Conversation(
      id: 'c-abdelrahman',
      peer: const ChatPerson(
        id: 'teacher-1',
        name: sampleTeacherName,
        role: LocalizedText(ar: 'معلّم التجويد', en: 'Tajweed teacher'),
      ),
      nextLesson: lesson,
      pinned: true,
      unread: 2,
      presence: const Presence(online: true),
      lastMessage: msg(
        'c-abdelrahman',
        42,
        const Duration(minutes: 12),
        MessageKind.text,
        text: 'أحسنت في تلاوة اليوم! راجع أحكام النون الساكنة قبل حصة الغد.',
      ),
    ),
    Conversation(
      id: 'c-maryam',
      peer: const ChatPerson(
        id: 'teacher-2',
        name: 'مريم الشافعي',
        role: LocalizedText(ar: 'معلّمة الحفظ', en: 'Memorization teacher'),
      ),
      presence: Presence(lastSeenAt: now.subtract(const Duration(minutes: 40))),
      lastMessage: msg(
        'c-maryam',
        16,
        const Duration(hours: 1, minutes: 5),
        MessageKind.recitation,
        text: 'الملك ١–١٠',
        mine: true,
        duration: const Duration(minutes: 1, seconds: 24),
        status: DeliveryStatus.delivered,
      ),
    ),
    Conversation(
      id: 'c-khaled',
      peer: const ChatPerson(
        id: 'teacher-3',
        name: 'خالد عبد العزيز',
        role: LocalizedText(ar: 'معلّم المراجعة', en: 'Revision teacher'),
      ),
      muted: true,
      unread: 1,
      lastMessage: msg(
        'c-khaled',
        9,
        const Duration(days: 1, hours: 3),
        MessageKind.homework,
        text: 'Revise Al-Mulk 1–10 before Thursday.',
      ),
    ),
    Conversation(
      id: 'c-fatima',
      peer: const ChatPerson(
        id: 'teacher-4',
        name: 'فاطمة يوسف',
        role: LocalizedText(ar: 'مسار الإجازة', en: 'Ijazah track'),
      ),
      presence: Presence(lastSeenAt: now.subtract(const Duration(days: 2))),
      lastMessage: msg(
        'c-fatima',
        13,
        const Duration(days: 3),
        MessageKind.voice,
        duration: const Duration(seconds: 42),
      ),
    ),
  ];
}

/// One scripted realtime step: fire [event] after [after] (from the
/// previous step).
typedef ChatScriptStep = ({Duration after, ChatEvent Function() event});

/// What the simulated teacher (or learner) does while the chat is open:
/// starts typing, sends a message, comes online, reads my message. The
/// data source gives the live message its seq.
List<ChatScriptStep> sampleChatScript(
  DateTime Function() now, {
  required bool teacher,
}) {
  final (typing, online, read, readId) = teacher
      ? ('c-yousef', 'c-layla', 'c-omar', 'c-omar-m7')
      : ('c-abdelrahman', 'c-fatima', 'c-maryam', 'c-maryam-m16');
  return [
    (
      after: const Duration(seconds: 3),
      event: () => TypingChanged(typing, typing: true),
    ),
    (
      after: const Duration(seconds: 4),
      event: () => MessageReceived(
        ChatMessage(
          id: '$typing-live',
          conversationId: typing,
          mine: false,
          kind: teacher ? MessageKind.text : MessageKind.lesson,
          sentAt: now(),
          seq: 0,
          text: teacher
              ? 'أستاذ، هل يمكن تأجيل حصة الغد ساعة؟'
              : 'ملخص حصة اليوم: أحكام النون الساكنة والتنوين',
          body: teacher ? null : const LessonBody(lessonId: 'lesson-b1'),
        ),
      ),
    ),
    (
      after: const Duration(seconds: 3),
      event: () => PresenceChanged(online, const Presence(online: true)),
    ),
    (
      after: const Duration(seconds: 4),
      event: () => MessageStatusChanged(read, readId, DeliveryStatus.read),
    ),
  ];
}
