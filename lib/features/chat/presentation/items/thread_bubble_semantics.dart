part of '../chat_thread_screen.dart';

/// What a screen reader hears for one bubble: who, what, the player's
/// progress, a recitation's grade, homework's status or a passage's ayat,
/// a file's name and size, the quote, edited, the time, my delivery and the
/// reactions.
String _bubbleLabel(BuildContext context, _Bubble of, PlaybackState? audio) {
  final _Bubble(:item, :peer, :zone, :actions) = of;
  final l10n = context.l10n;
  final m = item.message;
  final mine = m.mine;
  final shown = MessageRules.shown(m);
  final quote = m.deleted ? null : m.quote;
  final playing = audio != null && audio.messageId == m.id;
  final body = m.deleted ? null : m.body;
  return chatSpoken(context, [
    if (mine) l10n.chatYou else peer,
    chatMessageSummary(context, m),
    if (playing)
      l10n.chatProgress(
        chatClock(context, audio.position)!,
        chatClock(context, m.duration)!,
      ),
    ...switch (body) {
      AudioBody(:final grade?) => [
        chatSpoken(context, [l10n.chatGrade, grade.label, ...grade.notes]),
      ],
      _ when mine && m.kind == MessageKind.recitation && !m.deleted => [
        l10n.chatAwaitingGrade,
      ],
      HomeworkBody h => [
        ?_homeworkStatusLabel(context, m, h, actions.cards.now(), zone),
      ],
      QuranBody q => [_ayahRange(context, q)],
      AttachmentBody a when m.kind == MessageKind.file => [
        a.name,
        chatFileSize(context, a.bytes),
      ],
      _ => const <String>[],
    },
    if (quote != null) l10n.chatReplyingTo(quote.mine ? 'yes' : 'no', peer),
    if (m.edited && !m.deleted) l10n.chatEdited,
    context.fmt.time(m.sentAt, zone),
    if (mine) l10n.chatDelivery(m.status.name),
    if (shown.isNotEmpty)
      l10n.chatReactions(
        chatSpoken(context, [
          for (final (r, n) in shown)
            '${l10n.chatReaction(r.name)} ${context.fmt.digits('$n')}',
        ]),
      ),
  ]);
}

/// The screen reader's actions on one bubble, besides options (long-press)
/// and Retry (tap): Reply, “Show the original message”, Play or Pause and
/// Speed, mark homework done or not, Open passage, and open a photo, a
/// video or a file.
Map<CustomSemanticsAction, VoidCallback> _bubbleSemanticActions(
  BuildContext context,
  _Bubble of,
  PlaybackState? audio,
) {
  final _Bubble(:item, :actions) = of;
  final l10n = context.l10n;
  final m = item.message;
  final quote = m.deleted ? null : m.quote;
  final jump = actions.quote;
  final playing = audio != null && audio.messageId == m.id && audio.playing;
  final homework = m.body;
  final open = m.deleted || m.body is! AttachmentBody
      ? null
      : switch (m.kind) {
          MessageKind.image => l10n.chatViewPhoto,
          MessageKind.video => l10n.chatPlayVideo,
          MessageKind.file => l10n.chatOpenFile,
          _ => null,
        };
  return {
    if (MessageRules.canReply(m))
      CustomSemanticsAction(label: l10n.chatMessageAction('reply')): () =>
          actions.reply(m),
    if (quote != null && jump != null)
      CustomSemanticsAction(label: l10n.chatShowQuoted): () => jump(quote),
    if (audio != null) ...{
      CustomSemanticsAction(
        label: playing ? l10n.chatPause : l10n.chatPlay,
      ): () =>
          actions.audio.toggle(m),
      CustomSemanticsAction(
        label: l10n.chatSpeed(chatSpeedLabel(context, audio.speed)),
      ): actions.audio.speed,
    },
    if (MessageRules.canMarkHomework(m) && homework is HomeworkBody)
      CustomSemanticsAction(
        label: homework.done ? l10n.chatMarkNotDone : l10n.chatMarkDone,
      ): () =>
          actions.cards.homework(m),
    if (!m.deleted && m.body is QuranBody)
      CustomSemanticsAction(label: l10n.chatOpenPassage): () =>
          actions.cards.passage(m),
    if (open != null)
      CustomSemanticsAction(label: open): () => actions.cards.media(m),
  };
}
