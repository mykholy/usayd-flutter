part of '../chat_thread_screen.dart';

/// The composer's voice recorder (USYD-768, behind `recording_v1`).
///
/// A tap on the mic starts recording. The field gives way to the recording
/// bar, and the round button sends. Delete, Back or leaving the thread
/// throws the recording away. Under [VoiceRules.shortest] it is not sent;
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

  @override
  void dispose() {
    if (_recording) unawaited(_recorder.cancel());
    unawaited(_listening?.cancel());
    _take.dispose();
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
    setState(() => _recording = false);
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
