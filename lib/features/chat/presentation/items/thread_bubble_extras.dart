part of '../chat_thread_screen.dart';

/// The message a reply answers: who wrote it and what it said, behind a
/// bar in the accent. A tap goes to the original.
class _BubbleQuote extends StatelessWidget {
  const _BubbleQuote({
    required this.quote,
    required this.onBrand,
    required this.peer,
    this.onTap,
  });

  final MessageQuote quote;

  /// Inside my own (brand-coloured) bubble.
  final bool onBrand;
  final String peer;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final accent = onBrand ? c.lamp : c.txBrand;
    final summary = chatQuoteSummary(context, quote);
    final rtl = ThreadRules.isRtl(summary) ?? context.isRtl;
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(UsaydRadius.sm),
        child: ColoredBox(
          color: onBrand ? c.txOnBrand.withValues(alpha: 0.12) : c.bgSunken,
          child: IntrinsicHeight(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(color: accent, child: const SizedBox(width: 3)),
                Flexible(
                  child: Padding(
                    padding: const EdgeInsetsDirectional.fromSTEB(
                      UsaydSpace.s8,
                      UsaydSpace.s6,
                      UsaydSpace.s10,
                      UsaydSpace.s6,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quote.mine ? context.l10n.chatYou : peer,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.labelS.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textDirection: rtl
                              ? TextDirection.rtl
                              : TextDirection.ltr,
                          style: t.caption.copyWith(
                            color: onBrand ? c.txOnBrand2 : c.tx2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The reactions under the bubble, overlapping its edge. Mine is ringed in
/// lamp gold; a tap on a reaction toggles mine. A new one pops in.
class _BubbleReactions extends StatelessWidget {
  const _BubbleReactions({required this.message, required this.onReact});

  final ChatMessage message;
  final ValueChanged<ChatReaction> onReact;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final motion = context.motion;
    return Transform.translate(
      offset: const Offset(0, -UsaydSpace.s8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s12),
        child: Wrap(
          spacing: UsaydSpace.s4,
          runSpacing: UsaydSpace.s4,
          children: [
            for (final (reaction, count) in MessageRules.shown(message))
              TweenAnimationBuilder<double>(
                key: ValueKey(reaction),
                tween: Tween(begin: motion.enabled ? 0.4 : 1, end: 1),
                duration: motion.slow,
                curve: Curves.easeOutBack,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: GestureDetector(
                  onTap: () => onReact(reaction),
                  child: AnimatedContainer(
                    duration: motion.base,
                    padding: const EdgeInsets.symmetric(
                      horizontal: UsaydSpace.s8,
                      vertical: UsaydSpace.s2,
                    ),
                    decoration: BoxDecoration(
                      color: message.myReaction == reaction
                          ? c.bgAccentSoft
                          : c.bgRaised,
                      borderRadius: BorderRadius.circular(UsaydRadius.full),
                      border: Border.all(
                        color: message.myReaction == reaction ? c.lamp : c.line,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: UsaydSpace.s2,
                      children: [
                        Text(reaction.emoji, style: t.labelS),
                        if (count > 1)
                          Text(
                            context.fmt.digits('$count'),
                            style: t.caption.copyWith(color: c.tx2),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
