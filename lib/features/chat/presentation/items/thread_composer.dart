part of '../chat_thread_screen.dart';

/// The composer: a rounded field that grows to five lines and follows the
/// direction of what is typed, beside one round button. While the field is
/// empty the button is the mic; with the first letter it turns into Send.
/// Offline, a note says the messages wait for the connection; otherwise the
/// screen's notes (an action's result) show there. While replying, the
/// quote sits above the field; while editing, the field holds the message
/// and the button saves it. A teacher gets quick replies while the field is
/// empty (USYD-767).
class _Composer extends StatefulWidget {
  const _Composer({
    required this.viewModel,
    required this.thread,
    required this.note,
    required this.say,
  });

  final ThreadViewModel viewModel;
  final ChatThread thread;
  final ValueListenable<_Note?> note;
  final _Say say;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  final _text = TextEditingController();
  final _focus = FocusNode();

  bool get _hasText => _text.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void didUpdateWidget(_Composer old) {
    super.didUpdateWidget(old);
    final editing = widget.thread.editing;
    final before = old.thread.editing;
    if (editing != null && editing.id != before?.id) {
      _text.value = TextEditingValue(
        text: editing.text,
        selection: TextSelection.collapsed(offset: editing.text.length),
      );
      _focus.requestFocus();
    } else if (editing == null && before != null) {
      _text.clear(); // Saved or dropped: the field is free again.
    }
    final reply = widget.thread.replyTo;
    if (reply != null && reply.id != old.thread.replyTo?.id) {
      _focus.requestFocus();
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text;
    if (text.trim().isEmpty) return;
    unawaited(HapticFeedback.lightImpact());
    if (widget.thread.editing != null) return unawaited(_save(text));
    widget.viewModel.send(text);
    _text.clear();
  }

  /// Saving ends the edit, which clears the field.
  Future<void> _save(String text) async {
    final saved = await widget.viewModel.saveEdit(text);
    if (!saved && mounted) {
      widget.say(UsaydIcons.circleAlert, context.l10n.chatActionFailed);
    }
  }

  /// A quick reply goes into the field, not straight out.
  void _quick(String text) {
    unawaited(HapticFeedback.selectionClick());
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
    widget.viewModel.composing(text);
    _focus.requestFocus();
  }

  /// Recording comes with USYD-768 (and `recording_v1`): a note for now.
  void _voice() {
    unawaited(HapticFeedback.selectionClick());
    widget.say(UsaydIcons.mic, context.l10n.chatVoiceSoon);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final motion = context.motion;
    final rtl = ThreadRules.isRtl(_text.text) ?? context.isRtl;
    final thread = widget.thread;
    final editing = thread.editing;
    final target = editing ?? thread.replyTo;
    final quick =
        editing == null &&
        !_hasText &&
        context.read<SessionCubit>().state.data.isTeacher;
    final action = editing != null
        ? _ComposerAction.save
        : _hasText
        ? _ComposerAction.send
        : _ComposerAction.mic;
    final top = ValueListenableBuilder<_Note?>(
      valueListenable: widget.note,
      child: quick ? _QuickReplies(onPick: _quick) : null,
      builder: (context, said, chips) {
        final note = thread.online
            ? said
            : (icon: UsaydIcons.wifiOff, text: l10n.chatOfflineHint);
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (note != null) _ComposerNote(icon: note.icon, text: note.text),
            if (target != null)
              _ComposerTarget(
                message: target,
                editing: editing != null,
                peer: thread.conversation.peer.name,
                onClose: widget.viewModel.cancelTarget,
              ),
            ?chips,
          ],
        );
      },
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgPage,
        border: Border(top: BorderSide(color: c.line)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            UsaydSpace.gutter,
            UsaydSpace.s8,
            UsaydSpace.s12,
            UsaydSpace.s10,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // AnimatedSize cannot run with a zero duration (reduced
              // motion): the note and the quote then just appear.
              if (motion.enabled)
                AnimatedSize(
                  duration: motion.base,
                  curve: UsaydMotion.standardCurve,
                  alignment: Alignment.bottomCenter,
                  child: top,
                )
              else
                top,
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: UsaydSpace.s8,
                children: [
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: c.bgRaised,
                        borderRadius: BorderRadius.circular(UsaydRadius.xl),
                        border: Border.all(color: c.line),
                      ),
                      child: TextField(
                        controller: _text,
                        focusNode: _focus,
                        minLines: 1,
                        maxLines: 5,
                        keyboardType: TextInputType.multiline,
                        textCapitalization: TextCapitalization.sentences,
                        textDirection: rtl
                            ? TextDirection.rtl
                            : TextDirection.ltr,
                        onChanged: widget.viewModel.composing,
                        style: context.type.body.copyWith(color: c.tx),
                        cursorColor: c.txBrand,
                        decoration: InputDecoration(
                          hintText: l10n.chatComposerHint,
                          hintStyle: context.type.body.copyWith(color: c.tx3),
                          filled: false,
                          isDense: true,
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: UsaydSpace.s16,
                            vertical: UsaydSpace.s12,
                          ),
                        ),
                      ),
                    ),
                  ),
                  _ComposerButton(
                    action: action,
                    onTap: action == _ComposerAction.mic ? _voice : _send,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
