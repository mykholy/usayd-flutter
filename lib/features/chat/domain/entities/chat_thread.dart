import 'chat_entities.dart';

/// One page of history, oldest first (`GET …/messages?before=<seq>`).
class ThreadPage {
  const ThreadPage({required this.messages, required this.hasMore});

  final List<ChatMessage> messages;

  /// Older messages exist before the first one.
  final bool hasMore;
}

/// UX-CHAT-002 state: the conversation and the loaded part of its history.
class ChatThread {
  const ChatThread({
    required this.conversation,
    required this.messages,
    required this.hasMore,
    this.loadingOlder = false,
    this.unreadAtOpen = 0,
    this.online = true,
    this.replyTo,
    this.editing,
  });

  final Conversation conversation;

  /// Oldest first; my unconfirmed messages last, in the order I sent them.
  final List<ChatMessage> messages;
  final bool hasMore;

  /// An older page is on its way (the spinner at the top).
  final bool loadingOlder;

  /// Unread when the thread opened: the “New messages” line sits above
  /// them until the thread closes.
  final int unreadAtOpen;

  /// The live connection is up. While it is down my messages wait in the
  /// outbox and go out when it returns.
  final bool online;

  /// The message my next one replies to (its quote above the composer).
  final ChatMessage? replyTo;

  /// My message being edited in the composer.
  final ChatMessage? editing;

  ChatThread copyWith({
    Conversation? conversation,
    List<ChatMessage>? messages,
    bool? hasMore,
    bool? loadingOlder,
    bool? online,
  }) => ChatThread(
    conversation: conversation ?? this.conversation,
    messages: messages ?? this.messages,
    hasMore: hasMore ?? this.hasMore,
    loadingOlder: loadingOlder ?? this.loadingOlder,
    unreadAtOpen: unreadAtOpen,
    online: online ?? this.online,
    replyTo: replyTo,
    editing: editing,
  );

  /// What the composer is working on: a reply, an edit, or neither.
  ChatThread withTarget({ChatMessage? replyTo, ChatMessage? editing}) =>
      ChatThread(
        conversation: conversation,
        messages: messages,
        hasMore: hasMore,
        loadingOlder: loadingOlder,
        unreadAtOpen: unreadAtOpen,
        online: online,
        replyTo: replyTo,
        editing: editing,
      );
}
