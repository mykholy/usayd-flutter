part of '../chat_thread_screen.dart';

/// What the round button beside the field does: `voice` sends the voice
/// note being recorded; `hold` is the mic held down to record.
enum _ComposerAction { mic, send, save, voice, hold }

/// Mic while the field is empty, Send once there is text or while
/// recording, a check while editing: they swap with a quick turn and
/// scale. The mic's [hint] says what a tap does.
class _ComposerButton extends StatelessWidget {
  const _ComposerButton({
    required this.action,
    required this.hint,
    required this.onTap,
  });

  final _ComposerAction action;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    const size = 48.0;
    final lit = action != _ComposerAction.mic;
    final (icon, label) = switch (action) {
      _ComposerAction.mic => (UsaydIcons.mic, l10n.chatKind('voice')),
      _ComposerAction.send => (UsaydIcons.sendHorizontal, l10n.chatSend),
      _ComposerAction.save => (UsaydIcons.check, l10n.chatSave),
      _ComposerAction.voice => (UsaydIcons.sendHorizontal, l10n.chatRecordSend),
      _ComposerAction.hold => (UsaydIcons.mic, l10n.chatRecording),
    };
    return Semantics(
      button: true,
      label: label,
      hint: lit ? null : hint,
      onTap: onTap,
      excludeSemantics: true,
      // The held mic grows under the finger.
      child: AnimatedScale(
        scale: action == _ComposerAction.hold ? 1.2 : 1,
        duration: context.motion.fast,
        child: AnimatedContainer(
          duration: context.motion.base,
          curve: UsaydMotion.standardCurve,
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: lit ? c.lamp : c.bgRaised,
            border: Border.all(color: lit ? c.lamp : c.line),
            boxShadow: [
              if (lit)
                BoxShadow(
                  color: c.lamp.withValues(alpha: 0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: AnimatedSwitcher(
                duration: context.motion.base,
                transitionBuilder: (child, animation) => RotationTransition(
                  turns: Tween(begin: 0.85, end: 1.0).animate(animation),
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: UsaydIcon(
                  icon,
                  key: ValueKey(action),
                  directional: icon == UsaydIcons.sendHorizontal,
                  color: lit ? c.onLamp : c.tx2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A quiet line above the field, announced when it appears.
class _ComposerNote extends StatelessWidget {
  const _ComposerNote({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Padding(
      padding: const EdgeInsetsDirectional.only(
        start: UsaydSpace.s4,
        bottom: UsaydSpace.s8,
      ),
      child: Semantics(
        liveRegion: true,
        child: Row(
          spacing: UsaydSpace.s6,
          children: [
            UsaydIcon(icon, size: UsaydSize.iconS, color: c.tx2),
            Expanded(
              child: Text(
                text,
                style: context.type.caption.copyWith(color: c.tx2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// What the next Send does to another message: the quote of the message I
/// reply to, or the message I edit. The cross drops it.
class _ComposerTarget extends StatelessWidget {
  const _ComposerTarget({
    required this.message,
    required this.editing,
    required this.peer,
    required this.onClose,
  });

  final ChatMessage message;
  final bool editing;
  final String peer;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final l10n = context.l10n;
    final accent = editing ? c.lamp : c.txBrand;
    final summary = chatMessageSummary(context, message);
    final title = editing
        ? l10n.chatEditing
        : message.mine
        ? l10n.chatYou
        : peer;
    final spoken = editing
        ? l10n.chatEditing
        : l10n.chatReplyingTo(message.mine ? 'yes' : 'no', peer);
    return Padding(
      padding: const EdgeInsets.only(bottom: UsaydSpace.s8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(UsaydRadius.md),
        child: ColoredBox(
          color: c.bgSunken,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ColoredBox(color: accent, child: const SizedBox(width: 3)),
                Expanded(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    label: chatSpoken(context, [spoken, summary]),
                    excludeSemantics: true,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        UsaydSpace.s12,
                        UsaydSpace.s8,
                        UsaydSpace.s4,
                        UsaydSpace.s8,
                      ),
                      child: Row(
                        spacing: UsaydSpace.s8,
                        children: [
                          UsaydIcon(
                            editing ? UsaydIcons.pencil : UsaydIcons.reply,
                            size: UsaydSize.iconS,
                            color: accent,
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.labelS.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  summary,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: t.caption.copyWith(color: c.tx2),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: onClose,
                  tooltip: l10n.commonCancel,
                  icon: UsaydIcon(
                    UsaydIcons.x,
                    size: UsaydSize.iconS,
                    color: c.tx2,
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
