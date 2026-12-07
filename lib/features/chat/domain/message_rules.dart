import 'entities/chat_entities.dart';

/// What can be done with one message (USYD-767): the long-press menu, the
/// swipe to reply and the reactions. Pure rules, without UI.
///
/// The 15-minute windows come from the USYD-767 scope; the owner confirms
/// them with the backend contract (USYD-757).
abstract final class MessageRules {
  /// My text messages can be edited for this long after sending.
  static const editWindow = Duration(minutes: 15);

  /// My messages can be deleted for everyone for this long after sending.
  static const deleteWindow = Duration(minutes: 15);

  static bool _live(ChatMessage m) =>
      !m.pending && !m.deleted && m.kind != MessageKind.system;

  static bool _within(ChatMessage m, DateTime now, Duration window) =>
      now.difference(m.sentAt) < window;

  /// Confirmed, not deleted and not a system notice.
  static bool canReply(ChatMessage m) => _live(m);

  static bool canReact(ChatMessage m) => _live(m);

  /// Anything with text, even before the server confirms it.
  static bool canCopy(ChatMessage m) => !m.deleted && m.text.trim().isNotEmpty;

  /// My own text, inside [editWindow].
  static bool canEdit(ChatMessage m, DateTime now) =>
      m.mine &&
      _live(m) &&
      m.kind == MessageKind.text &&
      _within(m, now, editWindow);

  /// Mine, inside [deleteWindow].
  static bool canDeleteForEveryone(ChatMessage m, DateTime now) =>
      m.mine && _live(m) && _within(m, now, deleteWindow);

  /// Any message can leave my view, except a system notice. Of my messages
  /// not confirmed yet, only a failed one: it just leaves the outbox (one
  /// still sending may be on the wire already).
  static bool canDeleteForMe(ChatMessage m) =>
      m.kind != MessageKind.system &&
      (!m.pending || m.status == DeliveryStatus.failed);

  /// Only the other side's messages.
  static bool canReport(ChatMessage m) => !m.mine && _live(m);

  /// My reaction after choosing [reaction]: the same one again takes it
  /// back; another one replaces it.
  static ChatReaction? nextReaction(ChatMessage m, ChatReaction reaction) =>
      m.myReaction == reaction ? null : reaction;

  /// [m] with my reaction set to [mine] (null: none), counts adjusted.
  static ChatMessage react(ChatMessage m, ChatReaction? mine) {
    final counts = {...m.reactions};
    final before = m.myReaction;
    if (before != null) {
      final left = (counts[before] ?? 1) - 1;
      left > 0 ? counts[before] = left : counts.remove(before);
    }
    if (mine != null) counts[mine] = (counts[mine] ?? 0) + 1;
    return m.copyWith(
      reactions: counts,
      myReaction: mine,
      noReaction: mine == null,
    );
  }

  /// The reactions to show, in the picker's order.
  static List<(ChatReaction, int)> shown(ChatMessage m) => [
    for (final r in ChatReaction.values)
      if ((m.reactions[r] ?? 0) > 0) (r, m.reactions[r]!),
  ];

  /// [m] with new text, marked edited at [now].
  static ChatMessage edit(ChatMessage m, String text, DateTime now) =>
      m.copyWith(text: text.trim(), editedAt: now);

  /// What is left after a delete for everyone: no text, no attachment, no
  /// reactions.
  static ChatMessage tombstone(ChatMessage m) => m.copyWith(
    text: '',
    deleted: true,
    reactions: const {},
    noReaction: true,
    noBody: true,
  );

  /// Homework the teacher set, for the learner who got it: Done marks it,
  /// and again takes it back (USYD-768).
  static bool canMarkHomework(ChatMessage m) =>
      !m.mine &&
      _live(m) &&
      m.kind == MessageKind.homework &&
      m.body is HomeworkBody;

  /// [m] with its homework marked [done] or not; anything else unchanged.
  static ChatMessage markHomework(ChatMessage m, {required bool done}) =>
      switch (m.body) {
        HomeworkBody(:final due) => m.copyWith(
          body: HomeworkBody(due: due, done: done),
        ),
        _ => m,
      };

  /// Where homework stands at [now]: done, past its due time, or open.
  static HomeworkStatus homeworkStatus(HomeworkBody h, DateTime now) => h.done
      ? HomeworkStatus.done
      : h.due != null && now.isAfter(h.due!)
      ? HomeworkStatus.overdue
      : HomeworkStatus.open;

  /// A voice note or a recitation with a length: it gets the player.
  static bool playable(ChatMessage m) =>
      !m.deleted &&
      (m.kind == MessageKind.voice || m.kind == MessageKind.recitation) &&
      (m.duration ?? Duration.zero) > Duration.zero;

  /// At most this many emoji show large (USYD-768).
  static const largeEmojiMax = 3;

  /// One emoji: a flag (two regional indicators), or a pictograph with its
  /// variation selector or skin tone, joined by ZWJ into a family or a job.
  static const _emoji =
      r'(?:\p{Regional_Indicator}{2}|\p{Extended_Pictographic}'
      r'[\u{FE0F}\p{Emoji_Modifier}]?'
      r'(?:\u{200D}\p{Extended_Pictographic}[\u{FE0F}\p{Emoji_Modifier}]?)*)';

  static final _largeEmoji = RegExp(
    '^(?:$_emoji\\s*){1,$largeEmojiMax}\$',
    unicode: true,
  );

  /// A text message of one to [largeEmojiMax] emoji and nothing else: it
  /// shows large, without a bubble.
  static bool largeEmoji(ChatMessage m) =>
      m.kind == MessageKind.text &&
      !m.deleted &&
      m.quote == null &&
      _largeEmoji.hasMatch(m.text.trim());
}

/// See [MessageRules.homeworkStatus].
enum HomeworkStatus { open, overdue, done }
