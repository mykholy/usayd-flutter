part of '../chat_thread_screen.dart';

/// The composer's voice recorder (USYD-768, behind `recording_v1`).
///
/// A tap on the mic starts recording. The field gives way to the recording
/// bar, and the round button sends. Holding the mic records too: sliding
/// toward the start edge throws it away, sliding up locks it (then it
/// works as after a tap), and letting go sends it. Delete, Back or leaving
/// the thread throws the recording away. Under [VoiceRules.shortest] it is not sent;
/// at [VoiceRules.longest] it is sent as it is. Without a recorder
/// (production for now) the mic says voice messages are coming.
mixin _ComposerRecord on State<_Composer>, _ComposerEmoji {
  /// The levels the bar keeps; it shows as many as fit.
  static const _kept = 96;

  final _recorder = sl<ChatRecorder>();
  final _take = ValueNotifier<_Take>((elapsed: Duration.zero, levels: []));
  StreamSubscription<RecorderLevel>? _listening;
  bool _recording = false;
  bool _starting = false;

  /// Recording while the finger stays on the mic; [_slide] is how far it
  /// moved toward the start edge (x) and up (y).
  bool _held = false;
  final _slide = ValueNotifier(Offset.zero);

  /// The finger let go before the recording started.
  bool _lifted = false;

  @override
  void dispose() {
    if (_recording) unawaited(_recorder.cancel());
    unawaited(_listening?.cancel());
    _take.dispose();
    _slide.dispose();
    super.dispose();
  }

  Future<void> _record() async {
    final l10n = context.l10n;
    unawaited(HapticFeedback.selectionClick());
    if (!_recorder.available) {
      return widget.say(UsaydIcons.mic, l10n.chatVoiceSoon);
    }
    if (_starting || _recording) return;
    _starting = true;
    try {
      await _recorder.start();
    } on Failure catch (f) {
      if (mounted) {
        widget.say(
          UsaydIcons.mic,
          f.kind == FailureKind.notIntegrated
              ? l10n.chatVoiceSoon
              : l10n.chatRecordFailed,
        );
      }
      return;
    } finally {
      _starting = false;
    }
    if (!mounted) return unawaited(_recorder.cancel());
    if (_lifted) {
      _lifted = _held = false;
      unawaited(_recorder.cancel());
      return widget.say(UsaydIcons.mic, l10n.chatRecordShort);
    }
    unawaited(HapticFeedback.mediumImpact());
    _focus.unfocus();
    _closeEmoji();
    _take.value = (elapsed: Duration.zero, levels: const []);
    _listening = _recorder.levels.listen(_hear);
    setState(() => _recording = true);
    _announce(l10n.chatRecording);
  }

  void _hear(RecorderLevel heard) {
    final levels = [..._take.value.levels, heard.level];
    _take.value = (
      elapsed: heard.elapsed,
      levels: levels.length > _kept
          ? levels.sublist(levels.length - _kept)
          : levels,
    );
    if (heard.elapsed >= VoiceRules.longest) {
      unawaited(_sendVoice(limit: true));
    }
  }

  /// The bar gives way to the field again.
  void _stopListening() {
    unawaited(_listening?.cancel());
    _listening = null;
    _held = false;
    setState(() => _recording = false);
  }

  Future<void> _holdStart() async {
    if (_recording || _starting) return;
    _lifted = false;
    _slide.value = Offset.zero;
    _held = true;
    await _record();
    if (!_recording) _held = false;
  }

  void _holdMove(Offset moved) {
    if (!_recording || !_held) return;
    final toStart = context.isRtl ? moved.dx : -moved.dx;
    final up = -moved.dy;
    _slide.value = Offset(
      toStart.clamp(0, _Hold.cancelAt),
      up.clamp(0, _Hold.lockAt),
    );
    if (toStart >= _Hold.cancelAt) {
      unawaited(_dropVoice());
    } else if (up >= _Hold.lockAt) {
      unawaited(HapticFeedback.mediumImpact());
      setState(() => _held = false);
      _announce(context.l10n.chatRecordLocked);
    }
  }

  /// Letting go sends, unless the recording was locked or thrown away.
  void _holdEnd() {
    if (_starting && _held) {
      _lifted = true;
    } else if (_recording && _held) {
      unawaited(_sendVoice());
    }
  }

  Future<void> _sendVoice({bool limit = false}) async {
    if (!_recording) return;
    final l10n = context.l10n;
    final longest = chatClock(context, VoiceRules.longest)!;
    _stopListening();
    final voice = await _recorder.stop();
    if (!mounted) return;
    if (voice == null || voice.length < VoiceRules.shortest) {
      return widget.say(UsaydIcons.mic, l10n.chatRecordShort);
    }
    unawaited(HapticFeedback.lightImpact());
    widget.viewModel.sendVoice(voice);
    if (limit) widget.say(UsaydIcons.mic, l10n.chatRecordLimit(longest));
  }

  Future<void> _dropVoice() async {
    if (!_recording) return;
    final l10n = context.l10n;
    unawaited(HapticFeedback.selectionClick());
    _stopListening();
    await _recorder.cancel();
    if (mounted) widget.say(UsaydIcons.trash2, l10n.chatRecordDeleted);
  }

  void _announce(String message) => unawaited(
    SemanticsService.sendAnnouncement(
      View.of(context),
      message,
      Directionality.of(context),
    ),
  );
}
