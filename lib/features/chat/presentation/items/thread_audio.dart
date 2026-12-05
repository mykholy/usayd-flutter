part of '../chat_thread_screen.dart';

/// The thread's one player (USYD-768): its state for the bubbles, and
/// play, pause, seek and speed for their cards. Playing one note stops
/// any other; closing the thread stops it. Where playback is not wired yet
/// (production), a tap explains that instead.
mixin _ThreadAudio on State<_ThreadList> {
  final ChatPlayback _player = sl<ChatPlayback>();
  late final _playback = ValueNotifier<PlaybackState>(_player.state);
  StreamSubscription<PlaybackState>? _playbackChanges;

  late final _AudioControls _audio = (
    state: _playback,
    toggle: (m) => unawaited(_toggle(m)),
    speed: _player.cycleSpeed,
    seek: _player.seek,
  );

  @override
  void initState() {
    super.initState();
    _playbackChanges = _player.changes.listen((s) => _playback.value = s);
  }

  Future<void> _toggle(ChatMessage m) async {
    final now = _playback.value;
    if (now.messageId == m.id && now.playing) {
      _player.pause();
      return;
    }
    try {
      await _player.play(m);
    } on Failure {
      if (mounted) {
        widget.say(UsaydIcons.info, context.l10n.chatPlaybackSoon);
      }
    }
  }

  @override
  void dispose() {
    unawaited(_playbackChanges?.cancel());
    _player.stop();
    _playback.dispose();
    super.dispose();
  }
}

/// Rebuilds [builder] only when the player's state as [message] sees it
/// changes, so a playing note does not rebuild every other bubble.
class _PlaybackOf extends StatefulWidget {
  const _PlaybackOf({
    required this.message,
    required this.state,
    required this.builder,
  });

  final ChatMessage message;
  final ValueListenable<PlaybackState> state;
  final Widget Function(BuildContext context, PlaybackState state) builder;

  @override
  State<_PlaybackOf> createState() => _PlaybackOfState();
}

class _PlaybackOfState extends State<_PlaybackOf> {
  late PlaybackState _mine = widget.state.value.of(widget.message);

  @override
  void initState() {
    super.initState();
    widget.state.addListener(_changed);
  }

  @override
  void didUpdateWidget(_PlaybackOf old) {
    super.didUpdateWidget(old);
    if (old.state != widget.state) {
      old.state.removeListener(_changed);
      widget.state.addListener(_changed);
    }
    _mine = widget.state.value.of(widget.message);
  }

  void _changed() {
    final next = widget.state.value.of(widget.message);
    if (next != _mine) setState(() => _mine = next);
  }

  @override
  void dispose() {
    widget.state.removeListener(_changed);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context, _mine);
}
