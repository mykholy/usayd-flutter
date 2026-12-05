part of '../chat_thread_screen.dart';

/// What a bubble can ask of the thread.
typedef _BubbleActions = ({
  ValueChanged<ChatMessage> retry,
  ValueChanged<ChatMessage> options,
  ValueChanged<ChatMessage> reply,
  void Function(ChatMessage message, ChatReaction reaction) react,
  ValueChanged<MessageQuote>? quote,
  _AudioControls audio,
});

/// One message. Mine sit at the end on the brand night, theirs at the start
/// on a raised card. The time and my tick sit inside, after the text; each
/// message keeps its own reading direction. Rich kinds show their kind
/// (voice, recitation, homework…) above the text until their cards land
/// (USYD-768). A message that failed offers Retry.
///
/// USYD-767: a reply carries its quote on top (a tap goes to the original),
/// reactions sit under the bubble, a long-press (or the screen reader's)
/// opens the message options, and a swipe toward the reading end replies.
/// Screen readers also get Reply and “Show the original message”.
///
/// USYD-768: a voice note or a recitation plays in place; it follows the
/// player, and screen readers get Play or Pause and Speed.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.item,
    required this.peer,
    required this.zone,
    required this.maxWidth,
    required this.actions,
  });

  final ThreadBubble item;
  final String peer;
  final String zone;
  final double maxWidth;
  final _BubbleActions actions;

  @override
  Widget build(BuildContext context) {
    final m = item.message;
    if (!MessageRules.playable(m)) return _BubbleView(of: this);
    return _PlaybackOf(
      message: m,
      state: actions.audio.state,
      builder: (context, audio) => _BubbleView(of: this, audio: audio),
    );
  }
}

class _BubbleView extends StatelessWidget {
  const _BubbleView({required this.of, this.audio});

  final _Bubble of;

  /// The player as this message sees it; null when it does not play.
  final PlaybackState? audio;

  @override
  Widget build(BuildContext context) {
    final _Bubble(:item, :peer, :zone, :maxWidth, :actions) = of;
    final c = context.tokens;
    final t = context.type;
    final l10n = context.l10n;
    final m = item.message;
    final mine = m.mine;
    final failed = m.status == DeliveryStatus.failed;
    final time = context.fmt.time(m.sentAt, zone);
    final retry = failed ? () => actions.retry(m) : null;
    void options() => actions.options(m);
    final shown = MessageRules.shown(m);
    final quote = m.deleted ? null : m.quote;
    final jump = actions.quote;
    final audio = this.audio;
    final playing = audio != null && audio.messageId == m.id;
    final grade = switch (m.body) {
      AudioBody(:final grade?) => grade,
      _ => null,
    };
    final label = chatSpoken(context, [
      if (mine) l10n.chatYou else peer,
      chatMessageSummary(context, m),
      if (playing)
        l10n.chatProgress(
          chatClock(context, audio.position)!,
          chatClock(context, m.duration)!,
        ),
      if (grade != null)
        chatSpoken(context, [l10n.chatGrade, grade.label, ...grade.notes])
      else if (mine && m.kind == MessageKind.recitation)
        l10n.chatAwaitingGrade,
      if (quote != null) l10n.chatReplyingTo(quote.mine ? 'yes' : 'no', peer),
      if (m.edited && !m.deleted) l10n.chatEdited,
      time,
      if (mine) l10n.chatDelivery(m.status.name),
      if (shown.isNotEmpty)
        l10n.chatReactions(
          chatSpoken(context, [
            for (final (r, n) in shown)
              '${l10n.chatReaction(r.name)} ${context.fmt.digits('$n')}',
          ]),
        ),
    ]);
    return Padding(
      padding: EdgeInsets.only(top: item.first ? UsaydSpace.s8 : UsaydSpace.s2),
      child: Semantics(
        container: true,
        label: label,
        hint: failed ? l10n.chatNotSent : null,
        onTap: retry,
        onLongPress: options,
        customSemanticsActions: {
          if (MessageRules.canReply(m))
            CustomSemanticsAction(label: l10n.chatMessageAction('reply')): () =>
                actions.reply(m),
          if (quote != null && jump != null)
            CustomSemanticsAction(label: l10n.chatShowQuoted): () =>
                jump(quote),
          if (audio != null) ...{
            CustomSemanticsAction(
              label: playing && audio.playing ? l10n.chatPause : l10n.chatPlay,
            ): () =>
                actions.audio.toggle(m),
            CustomSemanticsAction(
              label: l10n.chatSpeed(chatSpeedLabel(context, audio.speed)),
            ): actions.audio.speed,
          },
        },
        excludeSemantics: true,
        child: GestureDetector(
          onTap: retry,
          onLongPress: options,
          // Only the bubble itself answers touches, not the row beside it.
          child: Align(
            alignment: mine
                ? AlignmentDirectional.centerEnd
                : AlignmentDirectional.centerStart,
            child: _SwipeToReply(
              onReply: MessageRules.canReply(m) ? () => actions.reply(m) : null,
              child: Column(
                crossAxisAlignment: mine
                    ? CrossAxisAlignment.end
                    : CrossAxisAlignment.start,
                spacing: UsaydSpace.s4,
                children: [
                  // A long-press target, so never under the touch minimum.
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: maxWidth,
                      minHeight: UsaydSize.touchMin,
                    ),
                    child: DecoratedBox(
                      decoration: _bubbleShape(c, item),
                      child: Padding(
                        padding: const EdgeInsetsDirectional.fromSTEB(
                          UsaydSpace.s14,
                          UsaydSpace.s8,
                          UsaydSpace.s12,
                          UsaydSpace.s6,
                        ),
                        child: _BubbleBody(
                          message: m,
                          peer: peer,
                          time: time,
                          onQuote: actions.quote,
                          audio: audio == null
                              ? null
                              : (state: audio, controls: actions.audio),
                        ),
                      ),
                    ),
                  ),
                  if (shown.isNotEmpty)
                    _BubbleReactions(
                      message: m,
                      onReact: (r) => actions.react(m, r),
                    ),
                  if (failed)
                    ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: UsaydSpace.s4,
                        children: [
                          UsaydIcon(
                            UsaydIcons.rotateCw,
                            size: UsaydSize.iconS,
                            color: c.err,
                          ),
                          Flexible(
                            child: Text(
                              l10n.chatNotSent,
                              style: t.caption.copyWith(color: c.err),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The bubble: mine on the brand night with a faint lamp glow, theirs on a
/// raised card with a hairline; runs join, the last one carries the tail.
ShapeDecoration _bubbleShape(UsaydColors c, ThreadBubble item) {
  final mine = item.message.mine;
  // The night brand on parchment; a lighter teal on the dark page.
  final mineBase = c.isDark ? c.bgBrandSoft : c.bgBrand;
  return ShapeDecoration(
    shape: ChatBubbleBorder(
      mine: mine,
      first: item.first,
      last: item.last,
      side: mine ? BorderSide.none : BorderSide(color: c.line),
    ),
    color: mine ? null : c.bgRaised,
    gradient: mine
        ? LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [
              mineBase,
              Color.lerp(mineBase, c.lamp, c.isDark ? 0.16 : 0.12)!,
            ],
          )
        : null,
    shadows: [
      BoxShadow(
        color: Colors.black.withValues(alpha: c.isDark ? 0.32 : 0.07),
        blurRadius: 12,
        offset: const Offset(0, 3),
      ),
    ],
  );
}
