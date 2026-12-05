import 'dart:math' as math;

import '../../features/chat/domain/entities/chat_entities.dart';
import 'fixture_chat_lines.dart';

const _min = Duration(minutes: 1);
const _day = Duration(days: 1);

/// Fatima's thread shows every rich kind (USYD-768). The teacher's side
/// (from the web, USYD-769): a Qur'an passage, homework, a file, a short
/// video. The learner's side: a photo, large emoji, a graded recitation and
/// a voice note. The conversation's last message, her voice note, follows.
final List<SampleLine> sampleFatimaLines = [
  SampleLine(_day * 4, false, MessageKind.text, 'مرحبًا بك في مسار الإجازة'),
  SampleLine(_day * 3 + _min * 60, false, MessageKind.system, 'booked'),
  SampleLine(
    _day * 3 + _min * 30,
    true,
    MessageKind.text,
    'جزاكِ الله خيرًا، متى نبدأ؟',
  ),
  SampleLine(
    _day * 3 + _min * 28,
    false,
    MessageKind.quran,
    'الفاتحة ١–٧',
    body: const QuranBody(surah: 1, fromAyah: 1, toAyah: 7),
  ),
  SampleLine(
    _day * 3 + _min * 25,
    false,
    MessageKind.homework,
    'احفظي الفاتحة مع مراجعة المدود',
    body: const HomeworkBody(),
    dueAfter: _day * 4,
  ),
  SampleLine(
    _day * 3 + _min * 22,
    false,
    MessageKind.file,
    '',
    body: const AttachmentBody(
      name: 'جدول المراجعة الأسبوعي.pdf',
      bytes: 245760,
      mime: 'application/pdf',
    ),
  ),
  SampleLine(
    _day * 3 + _min * 20,
    false,
    MessageKind.video,
    'شرح مخارج الحروف',
    duration: const Duration(minutes: 1, seconds: 12),
    body: const AttachmentBody(
      name: 'makharij.mp4',
      bytes: 8808038,
      mime: 'video/mp4',
      aspect: 16 / 9,
    ),
  ),
  SampleLine(
    _day * 3 + _min * 15,
    true,
    MessageKind.image,
    'هذه صفحة الحفظ اليوم',
    body: const AttachmentBody(
      name: 'IMG_2041.jpg',
      bytes: 1870000,
      mime: 'image/jpeg',
      aspect: 3 / 4,
    ),
  ),
  SampleLine(_day * 3 + _min * 12, true, MessageKind.text, '🤍🤲'),
  SampleLine(
    _day * 3 + _min * 10,
    true,
    MessageKind.recitation,
    'الفاتحة ١–٧',
    duration: const Duration(seconds: 58),
    body: const AudioBody(
      grade: RecitationGrade(label: 'ممتاز', notes: ['المدّ المتصل', 'الغنّة']),
    ),
  ),
  SampleLine(
    _day * 3 + _min * 5,
    true,
    MessageKind.voice,
    '',
    duration: const Duration(seconds: 19),
  ),
];

/// [given] completed for a sample: audio gets a waveform, homework its due
/// date [dueAfter] the message (or a body without one).
MessageBody? sampleBody(
  MessageKind kind,
  int seed, {
  MessageBody? given,
  DateTime? at,
  Duration? dueAfter,
}) => switch (given) {
  AudioBody(:final grade, waveform: []) => AudioBody(
    waveform: sampleWaveform(seed),
    grade: grade,
  ),
  HomeworkBody(:final done) when at != null && dueAfter != null => HomeworkBody(
    due: at.add(dueAfter),
    done: done,
  ),
  null when kind == MessageKind.voice || kind == MessageKind.recitation =>
    AudioBody(waveform: sampleWaveform(seed)),
  null when kind == MessageKind.homework => const HomeworkBody(),
  _ => given,
};

/// A speech-like waveform: phrases that swell and fade, with short pauses.
/// The same [seed] always gives the same bars.
List<double> sampleWaveform(int seed, {int bars = 40}) {
  final random = math.Random(seed);
  return [
    for (var i = 0; i < bars; i++)
      (0.15 +
              0.75 * math.sin(math.pi * ((i % 13) / 13)).abs() +
              0.25 * random.nextDouble())
          .clamp(0.08, 1.0)
          .toDouble(),
  ];
}
