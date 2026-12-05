part of '../chat_thread_screen.dart';

/// The composer: a rounded field that grows to five lines and follows the
/// direction of what is typed, beside one round button. While the field is
/// empty the button is the mic; with the first letter it turns into Send.
/// Offline, a note says the messages wait for the connection.
class _Composer extends StatefulWidget {
  const _Composer({required this.viewModel, required this.online});

  final ThreadViewModel viewModel;
  final bool online;

  @override
  State<_Composer> createState() => _ComposerState();
}

class _ComposerState extends State<_Composer> {
  /// How long the “voice messages are coming” note stays.
  static const _noteFor = Duration(seconds: 3);

  final _text = TextEditingController();
  Timer? _voiceNote;

  bool get _hasText => _text.text.trim().isNotEmpty;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _voiceNote?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _send() {
    if (!_hasText) return;
    unawaited(HapticFeedback.lightImpact());
    widget.viewModel.send(_text.text);
    _text.clear();
  }

  /// Recording comes with USYD-768 (and `recording_v1`): a note for now.
  void _voice() {
    unawaited(HapticFeedback.selectionClick());
    _voiceNote?.cancel();
    setState(() {
      _voiceNote = Timer(_noteFor, () {
        if (mounted) setState(() => _voiceNote = null);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final motion = context.motion;
    final rtl = ThreadRules.isRtl(_text.text) ?? context.isRtl;
    final note = !widget.online
        ? (UsaydIcons.wifiOff, l10n.chatOfflineHint)
        : _voiceNote != null
        ? (UsaydIcons.mic, l10n.chatVoiceSoon)
        : null;
    final noteView = note == null
        ? const SizedBox(width: double.infinity)
        : _ComposerNote(icon: note.$1, text: note.$2);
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
              // motion): the note then just appears.
              if (motion.enabled)
                AnimatedSize(
                  duration: motion.base,
                  curve: UsaydMotion.standardCurve,
                  alignment: Alignment.bottomCenter,
                  child: noteView,
                )
              else
                noteView,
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
                    send: _hasText,
                    onTap: _hasText ? _send : _voice,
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

/// Mic while the field is empty, Send once there is text: the two swap
/// with a quick turn and scale.
class _ComposerButton extends StatelessWidget {
  const _ComposerButton({required this.send, required this.onTap});

  final bool send;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    const size = 48.0;
    return Semantics(
      button: true,
      label: send ? l10n.chatSend : l10n.chatKind('voice'),
      hint: send ? null : l10n.chatVoiceSoon,
      onTap: onTap,
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: context.motion.base,
        curve: UsaydMotion.standardCurve,
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: send ? c.lamp : c.bgRaised,
          border: Border.all(color: send ? c.lamp : c.line),
          boxShadow: [
            if (send)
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
                send ? UsaydIcons.sendHorizontal : UsaydIcons.mic,
                key: ValueKey(send),
                directional: send,
                color: send ? c.onLamp : c.tx2,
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
