part of '../chat_thread_screen.dart';

/// The teacher's quick replies (USYD-767): short phrases in a row above the
/// field while it is empty. A tap puts the phrase in the field, to send as
/// it is or to finish first.
class _QuickReplies extends StatelessWidget {
  const _QuickReplies({required this.onPick});

  static const _keys = ['praise', 'revise', 'homework', 'lesson'];

  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      container: true,
      label: l10n.chatQuickReplies,
      explicitChildNodes: true,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.only(bottom: UsaydSpace.s4),
        child: Row(
          spacing: UsaydSpace.s8,
          children: [
            for (final key in _keys)
              _QuickReply(
                text: l10n.chatQuickReply(key),
                onTap: () => onPick(l10n.chatQuickReply(key)),
              ),
          ],
        ),
      ),
    );
  }
}

/// One phrase: a raised pill with a small spark, full touch height.
class _QuickReply extends StatelessWidget {
  const _QuickReply({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Semantics(
      button: true,
      label: text,
      onTap: onTap,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: context.mode.minTarget),
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: c.bgRaised,
                borderRadius: BorderRadius.circular(UsaydRadius.full),
                border: Border.all(color: c.line),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: UsaydSpace.s14,
                  vertical: UsaydSpace.s6,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: UsaydSpace.s6,
                  children: [
                    UsaydIcon(
                      UsaydIcons.sparkles,
                      size: UsaydSize.iconS,
                      color: c.txBrand,
                    ),
                    Text(
                      text,
                      style: context.type.labelS.copyWith(color: c.tx),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
