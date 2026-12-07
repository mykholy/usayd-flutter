import '../../features/chat/domain/entities/chat_entities.dart';
import 'fixture_chat_media.dart';

/// One scripted message: how long before now, who sent it, and what.
class SampleLine {
  const SampleLine(
    this.ago,
    this.mine,
    this.kind,
    this.text, {
    this.duration,
    this.quoteOf,
    this.reactions = const {},
    this.myReaction,
    this.edited = false,
    this.body,
    this.dueAfter,
  });

  final Duration ago;
  final bool mine;
  final MessageKind kind;
  final String text;
  final Duration? duration;

  /// The index of the earlier line this one replies to (USYD-767).
  final int? quoteOf;
  final Map<ChatReaction, int> reactions;
  final ChatReaction? myReaction;

  /// Edited two minutes after it was sent.
  final bool edited;

  /// The rich message's details (USYD-768); audio gets a waveform anyway.
  final MessageBody? body;

  /// Homework: due this long after it was set.
  final Duration? dueAfter;
}

const _min = Duration(minutes: 1);
const _hour = Duration(hours: 1);
const _day = Duration(days: 1);

/// The recent part of each sample thread (USYD-766), oldest first. The
/// conversation's last message follows it; `sampleThread` fills in the
/// older history.
/// System lines carry an event key: `booked`, `moved`.
final Map<String, List<SampleLine>> sampleRecentLines = {
  'c-abdelrahman': [
    SampleLine(
      _day + _hour * 3,
      false,
      MessageKind.text,
      'السلام عليكم، كيف كانت المراجعة اليوم؟',
    ),
    SampleLine(
      _day + _hour * 3 - _min * 4,
      true,
      MessageKind.text,
      'وعليكم السلام، راجعت سورة الملك كاملة والحمد لله',
    ),
    SampleLine(
      _day + _hour * 3 - _min * 5,
      true,
      MessageKind.recitation,
      'الملك ١–١٠',
      duration: _min + const Duration(seconds: 24),
      reactions: {ChatReaction.check: 1},
    ),
    SampleLine(
      _day + _hour * 2 + _min * 40,
      false,
      MessageKind.text,
      'ممتاز! انتبه لمدّ «الرحمن» في الآية الثالثة.',
      reactions: {ChatReaction.dua: 1},
      myReaction: ChatReaction.dua,
    ),
    SampleLine(
      _day + _hour * 2 + _min * 38,
      true,
      MessageKind.text,
      'Got it — I’ll practise the madd tonight.',
      quoteOf: 3,
      edited: true,
    ),
    SampleLine(
      _day + _hour * 2 + _min * 30,
      false,
      MessageKind.voice,
      '',
      duration: const Duration(seconds: 36),
    ),
    SampleLine(_hour * 3, false, MessageKind.system, 'booked'),
    SampleLine(
      _hour * 2,
      true,
      MessageKind.text,
      'أستاذ، هل نبدأ غدًا بسورة القلم؟',
    ),
    SampleLine(
      _hour + _min * 30,
      false,
      MessageKind.homework,
      'القلم ١–١٦',
      body: const HomeworkBody(done: true),
      dueAfter: _day,
    ),
    SampleLine(
      _min * 13,
      false,
      MessageKind.text,
      'نعم إن شاء الله، وسنراجع أحكام الإخفاء أيضًا.',
      quoteOf: 7,
    ),
  ],
  'c-maryam': [
    SampleLine(
      _hour * 3,
      false,
      MessageKind.text,
      'أرسل تلاوة الملك ١–١٠ عندما تكون جاهزًا',
    ),
    SampleLine(
      _hour * 2 + _min * 50,
      true,
      MessageKind.text,
      'إن شاء الله، بعد صلاة العصر',
      reactions: {ChatReaction.heart: 1},
    ),
    SampleLine(
      _hour * 2 + _min * 45,
      false,
      MessageKind.text,
      'ممتاز، وركّز على الوقف في الآية الخامسة',
    ),
    SampleLine(_hour + _min * 6, true, MessageKind.text, 'حاضر', quoteOf: 2),
  ],
  'c-khaled': [
    SampleLine(
      _day + _hour * 4,
      true,
      MessageKind.text,
      'Sorry, I missed yesterday’s revision.',
    ),
    SampleLine(
      _day + _hour * 3 + _min * 10,
      false,
      MessageKind.text,
      'No problem. Let’s catch up this week.',
    ),
  ],
  'c-fatima': sampleFatimaLines,
  'c-yousef': [
    SampleLine(
      _day + _hour * 2,
      true,
      MessageKind.text,
      'راجع أحكام النون الساكنة قبل حصة اليوم',
    ),
    SampleLine(
      _day + _hour + _min * 50,
      false,
      MessageKind.text,
      'إن شاء الله يا أستاذ',
      reactions: {ChatReaction.thumbsUp: 1},
      myReaction: ChatReaction.thumbsUp,
    ),
    SampleLine(_hour * 5, false, MessageKind.system, 'booked'),
    SampleLine(
      _min * 40,
      true,
      MessageKind.text,
      'أرسل لي تلاوة الملك ١–١٠ قبل الحصة',
    ),
  ],
  'c-omar': [
    SampleLine(
      _hour * 5,
      false,
      MessageKind.text,
      'أستاذ، أنهيت حفظ سورة النبأ',
    ),
    SampleLine(
      _hour * 3 + _min,
      true,
      MessageKind.text,
      'ما شاء الله! هذا واجب المراجعة',
    ),
  ],
  'c-layla': [
    SampleLine(
      _day + _hour * 3,
      true,
      MessageKind.text,
      'Great recitation today, Layla!',
    ),
    SampleLine(
      _day + _hour * 2 + _min * 20,
      false,
      MessageKind.text,
      'Thank you! Idgham is easier now.',
    ),
    SampleLine(
      _day + _hour * 2 + _min * 5,
      true,
      MessageKind.text,
      'See you on Sunday at the same time.',
    ),
  ],
};
