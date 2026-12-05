import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_samples.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_threads.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';
import 'package:usayd_flutter/features/chat/domain/message_rules.dart';

final _now = DateTime.utc(2026, 12, 1, 15, 55);

ChatMessage _m(
  String text, {
  MessageKind kind = MessageKind.text,
  bool deleted = false,
  MessageQuote? quote,
  MessageBody? body,
}) => ChatMessage(
  id: 'm1',
  conversationId: 'c',
  mine: true,
  kind: kind,
  sentAt: _now,
  seq: 1,
  text: text,
  deleted: deleted,
  quote: quote,
  body: body,
);

void main() {
  group('large emoji (USYD-768)', () {
    test('one to three emoji, and nothing else', () {
      for (final text in [
        '👍',
        '❤️',
        '🤍🤲',
        '👍 👍 👍',
        '🤲🏽',
        '👨‍👩‍👧',
        '🇪🇬',
        '  🌙  ',
      ]) {
        expect(MessageRules.largeEmoji(_m(text)), isTrue, reason: text);
      }
      for (final text in [
        '',
        'ok 👍',
        '👍👍👍👍',
        'جزاك الله خيرًا 🤲',
        '12',
      ]) {
        expect(MessageRules.largeEmoji(_m(text)), isFalse, reason: text);
      }
    });

    test('only plain text: not a reply, not deleted, not a caption', () {
      const quote = MessageQuote(
        messageId: 'm0',
        mine: false,
        kind: MessageKind.text,
      );
      expect(MessageRules.largeEmoji(_m('👍', quote: quote)), isFalse);
      expect(MessageRules.largeEmoji(_m('👍', deleted: true)), isFalse);
      expect(
        MessageRules.largeEmoji(_m('👍', kind: MessageKind.image)),
        isFalse,
      );
    });
  });

  test('a delete for everyone drops the attachment too', () {
    const photo = AttachmentBody(name: 'p.jpg', bytes: 10, aspect: 1);
    final gone = MessageRules.tombstone(
      _m('صفحة الحفظ', kind: MessageKind.image, body: photo),
    );
    expect(gone.body, isNull);
    expect(gone.text, isEmpty);
    expect(_m('x', body: photo).copyWith(text: 'y').body, same(photo));
  });

  test('a file shows its extension', () {
    AttachmentBody file(String name) => AttachmentBody(name: name, bytes: 1);
    expect(file('جدول المراجعة.pdf').extension, 'PDF');
    expect(file('notes.tar.gz').extension, 'GZ');
    expect(file('README').extension, isNull);
    expect(file('odd.').extension, isNull);
  });

  test('Fatima’s sample thread has every rich kind, with its body', () {
    final fatima = sampleConversations(
      _now,
      teacher: false,
      lessonAt: _now.add(const Duration(days: 1)),
    ).singleWhere((c) => c.id == 'c-fatima');
    final thread = sampleThread(fatima, _now, teacher: false);
    T one<T extends MessageBody>(MessageKind kind) =>
        thread.singleWhere((m) => m.kind == kind).body! as T;

    expect(one<QuranBody>(MessageKind.quran).toAyah, 7);
    expect(one<HomeworkBody>(MessageKind.homework).due!.isAfter(_now), isTrue);
    expect(one<AttachmentBody>(MessageKind.file).extension, 'PDF');
    expect(one<AttachmentBody>(MessageKind.video).aspect, 16 / 9);
    expect(one<AttachmentBody>(MessageKind.image).aspect, 3 / 4);
    final recitation = one<AudioBody>(MessageKind.recitation);
    expect(recitation.grade!.notes, hasLength(2));
    expect(recitation.waveform, hasLength(40));
    expect(recitation.waveform.every((v) => v > 0 && v <= 1), isTrue);
    final voices = thread.where((m) => m.kind == MessageKind.voice);
    expect(voices, hasLength(2));
    expect(
      voices.every((m) => (m.body! as AudioBody).waveform.isNotEmpty),
      isTrue,
    );
    expect(thread.where(MessageRules.largeEmoji), hasLength(1));
    expect(thread.last.id, fatima.lastMessage!.id);
  });
}
