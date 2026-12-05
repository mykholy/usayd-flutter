part of '../chat_thread_screen.dart';

/// One message. Mine sit at the end on the brand night, theirs at the start
/// on a raised card. The time and my tick sit inside, after the text; each
/// message keeps its own reading direction. Rich kinds show their kind
/// (voice, recitation, homework…) above the text until their cards land
/// (USYD-768). A message that failed offers Retry.
class _Bubble extends StatelessWidget {
  const _Bubble({
    super.key,
    required this.item,
    required this.peer,
    required this.zone,
    required this.maxWidth,
    required this.onRetry,
  });

  final ThreadBubble item;
  final String peer;
  final String zone;
  final double maxWidth;
  final ValueChanged<ChatMessage> onRetry;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final l10n = context.l10n;
    final m = item.message;
    final mine = m.mine;
    final failed = m.status == DeliveryStatus.failed;
    final fg = mine ? c.txOnBrand : c.tx;
    // The night brand on parchment; a lighter teal on the dark page.
    final mineBase = c.isDark ? c.bgBrandSoft : c.bgBrand;
    final time = context.fmt.time(m.sentAt, zone);
    final rtl = ThreadRules.isRtl(m.text) ?? context.isRtl;
    final kind = chatKindIcon(m.kind);
    final retry = failed ? () => onRetry(m) : null;
    final label = chatSpoken(context, [
      if (mine) l10n.chatYou else peer,
      chatMessageSummary(context, m),
      time,
      if (mine) l10n.chatDelivery(m.status.name),
    ]);
    return Padding(
      padding: EdgeInsets.only(top: item.first ? UsaydSpace.s8 : UsaydSpace.s2),
      child: Semantics(
        container: true,
        label: label,
        hint: failed ? l10n.chatNotSent : null,
        onTap: retry,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: retry,
          child: Column(
            crossAxisAlignment: mine
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            spacing: UsaydSpace.s4,
            children: [
              ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: DecoratedBox(
                  decoration: ShapeDecoration(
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
                              Color.lerp(
                                mineBase,
                                c.lamp,
                                c.isDark ? 0.16 : 0.12,
                              )!,
                            ],
                          )
                        : null,
                    shadows: [
                      BoxShadow(
                        color: Colors.black.withValues(
                          alpha: c.isDark ? 0.32 : 0.07,
                        ),
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      UsaydSpace.s14,
                      UsaydSpace.s8,
                      UsaydSpace.s12,
                      UsaydSpace.s6,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: UsaydSpace.s4,
                      children: [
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
                            if (m.text.isNotEmpty)
                              Text(
                                m.text,
                                textDirection: rtl
                                    ? TextDirection.rtl
                                    : TextDirection.ltr,
                                style: t.body.copyWith(color: fg),
                              ),
                            _BubbleMeta(time: time, message: m),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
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
    );
  }
}

/// “7:40 PM ✓✓” inside the bubble; the tick changes with a quick scale.
class _BubbleMeta extends StatelessWidget {
  const _BubbleMeta({required this.time, required this.message});

  final String time;
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final mine = message.mine;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: UsaydSpace.s4,
      children: [
        Text(
          time,
          style: context.type.caption.copyWith(
            color: mine ? c.txOnBrand2 : c.tx3,
            height: 1.2,
          ),
        ),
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
              onBrand: true,
            ),
          ),
      ],
    );
  }
}
