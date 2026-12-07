part of '../chat_thread_screen.dart';

/// The rounded field: the emoji key at its start (the keyboard key while
/// the emoji panel is open, USYD-768), then the text, which grows to five
/// lines and follows the direction of what is typed.
class _ComposerField extends StatelessWidget {
  const _ComposerField({
    required this.text,
    required this.focus,
    required this.emoji,
    required this.onEmoji,
    required this.onChanged,
    required this.onTap,
  });

  final TextEditingController text;
  final FocusNode focus;

  /// The emoji panel is open.
  final bool emoji;
  final VoidCallback onEmoji;
  final ValueChanged<String> onChanged;

  /// A tap in the field brings the keyboard back.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final rtl = ThreadRules.isRtl(text.text) ?? context.isRtl;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: BorderRadius.circular(UsaydRadius.xl),
        border: Border.all(color: c.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Semantics(
            button: true,
            label: emoji ? l10n.chatKeyboard : l10n.chatEmoji,
            excludeSemantics: true,
            onTap: onEmoji,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onEmoji,
              child: SizedBox.square(
                dimension: UsaydSize.touchMin,
                child: Center(
                  child: UsaydIcon(
                    emoji ? UsaydIcons.keyboard : UsaydIcons.smile,
                    size: UsaydSize.iconL,
                    color: emoji ? c.txBrand : c.tx3,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: text,
              focusNode: focus,
              minLines: 1,
              maxLines: 5,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
              onChanged: onChanged,
              onTap: onTap,
              style: context.type.body.copyWith(color: c.tx),
              cursorColor: c.txBrand,
              decoration: InputDecoration(
                hintText: l10n.chatComposerHint,
                // One line, even beside the emoji key at large text.
                hintMaxLines: 1,
                hintStyle: context.type.body.copyWith(color: c.tx3),
                filled: false,
                isDense: true,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsetsDirectional.fromSTEB(
                  0,
                  UsaydSpace.s12,
                  UsaydSpace.s16,
                  UsaydSpace.s12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
