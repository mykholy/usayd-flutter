import 'chat_entities.dart';

/// The reactions a message can get (USYD-767): one per person.
enum ChatReaction {
  thumbsUp('👍'),
  heart('❤️'),
  dua('🤲'),
  star('🌟'),
  check('✅');

  const ChatReaction(this.emoji);

  final String emoji;
}

/// The message a reply answers, as its quote shows it: who wrote it and
/// what it said when the reply was sent.
class MessageQuote {
  const MessageQuote({
    required this.messageId,
    required this.mine,
    required this.kind,
    this.text = '',
    this.duration,
  });

  MessageQuote.of(ChatMessage m)
    : this(
        messageId: m.id,
        mine: m.mine,
        kind: m.kind,
        text: m.text,
        duration: m.duration,
      );

  final String messageId;

  /// Written by the signed-in user.
  final bool mine;
  final MessageKind kind;
  final String text;
  final Duration? duration;
}
