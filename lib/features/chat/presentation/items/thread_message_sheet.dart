part of '../chat_thread_screen.dart';

/// What the long-press menu can do with one message.
enum _MessageChoice { reply, copy, edit, deleteMe, deleteAll, report }

/// Long-press on a message (USYD-767): its preview, the reactions, then
/// what [MessageRules] allows for it. Deleting and reporting ask first; the
/// result shows as a note above the composer.
Future<void> _showMessageOptions(
  BuildContext context, {
  required ThreadViewModel viewModel,
  required ChatMessage message,
  required String peer,
  required _Say say,
}) async {
  unawaited(HapticFeedback.mediumImpact());
  final l10n = context.l10n;
  final choice = await showModalBottomSheet<Object>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) =>
        _MessageSheet(message: message, peer: peer, now: viewModel.now()),
  );
  if (choice == null || !context.mounted) return;
  void failed() => say(UsaydIcons.circleAlert, l10n.chatActionFailed);
  switch (choice) {
    case final ChatReaction reaction:
      if (!await viewModel.react(message, reaction)) failed();
    case _MessageChoice.reply:
      viewModel.startReply(message);
    case _MessageChoice.copy:
      await Clipboard.setData(ClipboardData(text: message.text));
      say(UsaydIcons.copy, l10n.chatCopied);
    case _MessageChoice.edit:
      viewModel.startEdit(message);
    case _MessageChoice.deleteMe || _MessageChoice.deleteAll:
      final everyone = choice == _MessageChoice.deleteAll;
      final scope = everyone ? 'everyone' : 'me';
      final sure = await ConfirmDialog.show(
        context,
        title: l10n.chatDeleteTitle(scope),
        body: l10n.chatDeleteBody(scope),
        confirmLabel: l10n.chatDelete,
        destructive: true,
      );
      if (sure && !await viewModel.delete(message, everyone: everyone)) {
        failed();
      }
    case _MessageChoice.report:
      final sure = await ConfirmDialog.show(
        context,
        title: l10n.chatReportTitle,
        body: l10n.chatReportBody,
        confirmLabel: l10n.chatMessageAction('report'),
        destructive: true,
      );
      if (!sure) return;
      if (await viewModel.report(message)) {
        say(UsaydIcons.flag, l10n.chatReported);
      } else {
        failed();
      }
  }
}

class _MessageSheet extends StatelessWidget {
  const _MessageSheet({
    required this.message,
    required this.peer,
    required this.now,
  });

  final ChatMessage message;
  final String peer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final l10n = context.l10n;
    final m = message;
    final choices = [
      if (MessageRules.canReply(m)) (_MessageChoice.reply, UsaydIcons.reply),
      if (MessageRules.canCopy(m)) (_MessageChoice.copy, UsaydIcons.copy),
      if (MessageRules.canEdit(m, now))
        (_MessageChoice.edit, UsaydIcons.pencil),
      if (MessageRules.canDeleteForMe(m))
        (_MessageChoice.deleteMe, UsaydIcons.trash2),
      if (MessageRules.canDeleteForEveryone(m, now))
        (_MessageChoice.deleteAll, UsaydIcons.trash2),
      if (MessageRules.canReport(m)) (_MessageChoice.report, UsaydIcons.flag),
    ];
    void pick(Object choice) => Navigator.of(context).pop(choice);
    final summary = chatMessageSummary(context, m);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsetsDirectional.fromSTEB(
          UsaydSpace.gutter,
          0,
          UsaydSpace.gutter,
          UsaydSpace.s16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: c.bgSunken,
                borderRadius: BorderRadius.circular(UsaydRadius.md),
              ),
              child: Padding(
                padding: const EdgeInsets.all(UsaydSpace.s12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: UsaydSpace.s2,
                  children: [
                    Text(
                      m.mine ? l10n.chatYou : peer,
                      style: t.labelS.copyWith(
                        color: c.txBrand,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      summary,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      textDirection: ThreadRules.isRtl(summary) ?? context.isRtl
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: t.body.copyWith(color: c.tx),
                    ),
                  ],
                ),
              ),
            ),
            if (MessageRules.canReact(m)) ...[
              const SizedBox(height: UsaydSpace.s16),
              _ReactionBar(selected: m.myReaction, onPick: pick),
            ],
            const SizedBox(height: UsaydSpace.s8),
            for (final (i, (choice, icon)) in choices.indexed)
              ListRow(
                title: l10n.chatMessageAction(choice.name),
                leadingIcon: icon,
                showDivider: i < choices.length - 1,
                onTap: () => pick(choice),
              ),
          ],
        ),
      ),
    );
  }
}

/// The five reactions in large round buttons; mine is ringed. They pop in
/// one after another.
class _ReactionBar extends StatelessWidget {
  const _ReactionBar({required this.selected, required this.onPick});

  final ChatReaction? selected;
  final ValueChanged<ChatReaction> onPick;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final motion = context.motion;
    const size = 52.0;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (final (i, reaction) in ChatReaction.values.indexed)
          TweenAnimationBuilder<double>(
            tween: Tween(begin: motion.enabled ? 0.3 : 1, end: 1),
            duration: motion.enabled
                ? motion.base + Duration(milliseconds: 45 * i)
                : Duration.zero,
            curve: Curves.easeOutBack,
            builder: (context, scale, child) =>
                Transform.scale(scale: scale, child: child),
            child: Semantics(
              button: true,
              selected: reaction == selected,
              label: l10n.chatReaction(reaction.name),
              onTap: () => onPick(reaction),
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => onPick(reaction),
                child: AnimatedContainer(
                  duration: motion.base,
                  width: size,
                  height: size,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: reaction == selected ? c.bgAccentSoft : c.bgSunken,
                    border: Border.all(
                      color: reaction == selected ? c.lamp : c.line,
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    reaction.emoji,
                    style: context.type.h3.copyWith(height: 1),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
