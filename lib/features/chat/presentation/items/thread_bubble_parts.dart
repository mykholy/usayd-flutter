part of '../chat_thread_screen.dart';

/// Inside the bubble: the quote of a reply, the card of a rich message
/// (the player of a voice note or recitation, homework, a Qur'an passage or
/// a lesson summary, USYD-768) or else its kind, then the text with the
/// time and tick after it. A deleted message keeps only a quiet line.
class _BubbleBody extends StatelessWidget {
  const _BubbleBody({
    required this.message,
    required this.peer,
    required this.time,
    required this.zone,
    required this.cards,
    this.onQuote,
    this.audio,
    this.bare = false,
  });

  final ChatMessage message;
  final String peer;
  final String time;
  final String zone;
  final _CardActions cards;
  final ValueChanged<MessageQuote>? onQuote;

  /// The player, for a message that plays.
  final ({PlaybackState state, _AudioControls controls})? audio;

  /// One to three emoji, shown large without a bubble (USYD-768).
  final bool bare;

  static const _largeEmoji = 44.0;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final m = message;
    final mine = m.mine;
    final fg = mine ? c.txOnBrand : c.tx;
    final quiet = mine ? c.txOnBrand2 : c.tx3;
    final audio = m.deleted ? null : this.audio;
    final card = m.deleted || audio != null
        ? null
        : switch (m.body) {
            HomeworkBody h => _HomeworkCard(
              message: m,
              homework: h,
              zone: zone,
              actions: cards,
            ),
            QuranBody q => _QuranCard(
              message: m,
              passage: q,
              onOpen: () => cards.passage(m),
            ),
            LessonBody() => _LessonCard(message: m),
            AttachmentBody a when m.kind == MessageKind.image => _PhotoCard(
              media: a,
              mine: mine,
              onOpen: () => cards.media(m),
            ),
            AttachmentBody a when m.kind == MessageKind.video => _VideoCard(
              media: a,
              length: m.duration,
              mine: mine,
              onPlay: () => cards.media(m),
            ),
            AttachmentBody a when m.kind == MessageKind.file => _FileCard(
              media: a,
              mine: mine,
              onOpen: () => cards.media(m),
            ),
            _ => null,
          };
    final kind = m.deleted || audio != null || card != null
        ? null
        : chatKindIcon(m.kind);
    // These cards show the text themselves (a photo's or a video's caption
    // stays under it); a recitation's card names its passage.
    final ownText = switch (card) {
      _HomeworkCard() || _QuranCard() || _LessonCard() => true,
      _ => audio != null && m.kind == MessageKind.recitation,
    };
    final text = ownText ? '' : m.text;
    final quote = m.deleted ? null : m.quote;
    final rtl = ThreadRules.isRtl(m.text) ?? context.isRtl;
    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: UsaydSpace.s4,
      children: [
        if (quote != null)
          _BubbleQuote(
            quote: quote,
            onBrand: mine,
            peer: peer,
            onTap: onQuote == null ? null : () => onQuote!(quote),
          ),
        if (audio != null)
          _AudioCard(message: m, state: audio.state, controls: audio.controls),
        ?card,
        if (kind != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: UsaydSpace.s6,
            children: [
              UsaydIcon(
                kind,
                size: UsaydSize.iconS,
                color: mine ? c.lamp : c.txBrand,
              ),
              Flexible(
                child: Text(
                  chatKindLabel(context, m),
                  style: t.labelS.copyWith(
                    color: fg,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        Wrap(
          alignment: WrapAlignment.end,
          crossAxisAlignment: WrapCrossAlignment.end,
          spacing: UsaydSpace.s8,
          runSpacing: UsaydSpace.s2,
          children: [
            if (m.deleted)
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: UsaydSpace.s6,
                children: [
                  UsaydIcon(
                    UsaydIcons.ban,
                    size: UsaydSize.iconS,
                    color: quiet,
                  ),
                  Flexible(
                    child: Text(
                      context.l10n.chatDeleted,
                      style: t.body.copyWith(
                        color: quiet,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              )
            else if (text.isNotEmpty)
              Text(
                text,
                textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
                style: bare
                    ? t.body.copyWith(fontSize: _largeEmoji, height: 1.15)
                    : t.body.copyWith(color: fg),
              ),
            _BubbleMeta(time: time, message: m, bare: bare),
          ],
        ),
      ],
    );
  }
}

/// “Edited · 7:40 PM ✓✓” inside the bubble; the tick changes with a quick
/// scale.
class _BubbleMeta extends StatelessWidget {
  const _BubbleMeta({
    required this.time,
    required this.message,
    this.bare = false,
  });

  final String time;
  final ChatMessage message;

  /// On the page, not in my bubble: the page's colours.
  final bool bare;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final mine = message.mine;
    final style = context.type.caption.copyWith(
      color: mine && !bare ? c.txOnBrand2 : c.tx3,
      height: 1.2,
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: UsaydSpace.s4,
      children: [
        if (message.edited && !message.deleted)
          Text(
            context.l10n.chatEdited,
            style: style.copyWith(fontStyle: FontStyle.italic),
          ),
        Text(time, style: style),
        if (mine)
          AnimatedSwitcher(
            duration: context.motion.base,
            transitionBuilder: (child, animation) => ScaleTransition(
              scale: animation,
              child: FadeTransition(opacity: animation, child: child),
            ),
            child: DeliveryTick(
              key: ValueKey(message.status),
              status: message.status,
              onBrand: !bare,
            ),
          ),
      ],
    );
  }
}
