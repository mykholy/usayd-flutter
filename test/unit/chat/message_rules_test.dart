import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';
import 'package:usayd_flutter/features/chat/domain/inbox_rules.dart';
import 'package:usayd_flutter/features/chat/domain/message_rules.dart';

final _now = DateTime.utc(2026, 12, 1, 15, 55);

ChatMessage _m({
  bool mine = true,
  MessageKind kind = MessageKind.text,
  Duration ago = const Duration(minutes: 1),
  int seq = 7,
  String text = 'السلام عليكم',
  DeliveryStatus status = DeliveryStatus.sent,
  Map<ChatReaction, int> reactions = const {},
  ChatReaction? myReaction,
  bool deleted = false,
}) => ChatMessage(
  id: 'm$seq',
  conversationId: 'c',
  mine: mine,
  kind: kind,
  sentAt: _now.subtract(ago),
  seq: seq,
  text: text,
  status: status,
  reactions: reactions,
  myReaction: myReaction,
  deleted: deleted,
);

void main() {
  test('reply and react: live messages only', () {
    final pending = _m(seq: -1, status: DeliveryStatus.sending);
    final notice = _m(mine: false, kind: MessageKind.system, text: 'booked');
    final gone = _m(deleted: true, text: '');
    for (final m in [_m(), _m(mine: false), _m(kind: MessageKind.voice)]) {
      expect(MessageRules.canReply(m), isTrue);
      expect(MessageRules.canReact(m), isTrue);
    }
    for (final m in [pending, notice, gone]) {
      expect(MessageRules.canReply(m), isFalse);
      expect(MessageRules.canReact(m), isFalse);
    }
    expect(MessageRules.canCopy(pending), isTrue, reason: 'it has text');
    expect(MessageRules.canCopy(gone), isFalse);
    expect(
      MessageRules.canCopy(_m(kind: MessageKind.voice, text: ' ')),
      isFalse,
    );
  });

  test('edit and delete for everyone: mine, inside 15 minutes', () {
    const window = Duration(minutes: 15);
    expect(MessageRules.editWindow, window);
    expect(MessageRules.deleteWindow, window);
    final fresh = _m(ago: window - const Duration(seconds: 1));
    final old = _m(ago: window);
    expect(MessageRules.canEdit(fresh, _now), isTrue);
    expect(MessageRules.canEdit(old, _now), isFalse);
    expect(MessageRules.canDeleteForEveryone(fresh, _now), isTrue);
    expect(MessageRules.canDeleteForEveryone(old, _now), isFalse);

    final theirs = _m(mine: false);
    expect(MessageRules.canEdit(theirs, _now), isFalse);
    expect(MessageRules.canDeleteForEveryone(theirs, _now), isFalse);
    final recitation = _m(kind: MessageKind.recitation, text: 'الملك ١–١٠');
    expect(
      MessageRules.canEdit(recitation, _now),
      isFalse,
      reason: 'text only',
    );
    expect(MessageRules.canDeleteForEveryone(recitation, _now), isTrue);
    expect(MessageRules.canEdit(_m(deleted: true), _now), isFalse);
  });

  test('delete for me: anything but a notice; unconfirmed only if failed', () {
    expect(MessageRules.canDeleteForMe(_m(mine: false)), isTrue);
    expect(MessageRules.canDeleteForMe(_m(deleted: true)), isTrue);
    expect(
      MessageRules.canDeleteForMe(_m(mine: false, kind: MessageKind.system)),
      isFalse,
    );
    expect(
      MessageRules.canDeleteForMe(_m(seq: -1, status: DeliveryStatus.sending)),
      isFalse,
      reason: 'it may be on the wire',
    );
    expect(
      MessageRules.canDeleteForMe(_m(seq: -1, status: DeliveryStatus.failed)),
      isTrue,
    );
  });

  test('report: only the other side, and not a notice', () {
    expect(MessageRules.canReport(_m(mine: false)), isTrue);
    expect(MessageRules.canReport(_m()), isFalse);
    expect(
      MessageRules.canReport(_m(mine: false, kind: MessageKind.system)),
      isFalse,
    );
  });

  test('react: one per person; the same again takes it back', () {
    final m = _m(reactions: {ChatReaction.heart: 2});
    final liked = MessageRules.react(m, ChatReaction.thumbsUp);
    expect(liked.myReaction, ChatReaction.thumbsUp);
    expect(liked.reactions, {ChatReaction.heart: 2, ChatReaction.thumbsUp: 1});

    final next = MessageRules.nextReaction(liked, ChatReaction.heart);
    final swapped = MessageRules.react(liked, next);
    expect(swapped.reactions, {ChatReaction.heart: 3});

    expect(MessageRules.nextReaction(swapped, ChatReaction.heart), isNull);
    final back = MessageRules.react(swapped, null);
    expect(back.myReaction, isNull);
    expect(back.reactions, {ChatReaction.heart: 2});
  });

  test('shown: in the picker order, without zero counts', () {
    final m = _m(
      reactions: {
        ChatReaction.check: 1,
        ChatReaction.thumbsUp: 3,
        ChatReaction.star: 0,
      },
    );
    expect(MessageRules.shown(m), [
      (ChatReaction.thumbsUp, 3),
      (ChatReaction.check, 1),
    ]);
  });

  test('edit trims and marks; a tombstone keeps nothing', () {
    final edited = MessageRules.edit(_m(), '  وعليكم السلام ', _now);
    expect(edited.text, 'وعليكم السلام');
    expect(edited.edited, isTrue);
    expect(edited.editedAt, _now);

    final gone = MessageRules.tombstone(
      _m(reactions: {ChatReaction.dua: 1}, myReaction: ChatReaction.dua),
    );
    expect(gone.deleted, isTrue);
    expect(gone.text, isEmpty);
    expect(gone.reactions, isEmpty);
    expect(gone.myReaction, isNull);
  });

  test('a quote keeps the reply target as it was', () {
    final voice = _m(mine: false, kind: MessageKind.voice, text: '');
    final quote = MessageQuote.of(voice);
    expect(quote.messageId, 'm7');
    expect(quote.mine, isFalse);
    expect(quote.kind, MessageKind.voice);
  });

  test('message:updated changes the inbox row only for its last message', () {
    final last = _m(seq: 9);
    final c = Conversation(
      id: 'c',
      peer: const ChatPerson(id: 'p', name: 'مريم'),
      lastMessage: last,
    );
    final edited = MessageRules.edit(last, 'نص جديد', _now);
    expect(
      InboxRules.apply([c], MessageUpdated(edited)).single.lastMessage?.text,
      'نص جديد',
    );
    final older = MessageRules.tombstone(_m(seq: 3));
    expect(
      InboxRules.apply([c], MessageUpdated(older)).single.lastMessage,
      same(last),
    );
  });
}
