import 'dart:async';

import '../../features/chat/domain/chat_playback.dart';
import '../../features/chat/domain/entities/chat_entities.dart';

/// Dev playback (USYD-768): no sound, only the clock. The position moves
/// every [tick] at the chosen speed, so the waveform, the time and the
/// speed button behave as they will with the real player.
class FixtureChatPlayback implements ChatPlayback {
  FixtureChatPlayback({this.tick = const Duration(milliseconds: 100)});

  final Duration tick;
  final _changes = StreamController<PlaybackState>.broadcast(sync: true);
  PlaybackState _state = const PlaybackState();
  Duration _length = Duration.zero;
  Timer? _timer;

  @override
  PlaybackState get state => _state;

  @override
  Stream<PlaybackState> get changes => _changes.stream;

  void _emit(PlaybackState next) {
    _state = next;
    _changes.add(next);
  }

  @override
  Future<void> play(ChatMessage m) async {
    final length = m.duration;
    if (length == null || length <= Duration.zero) return;
    _timer?.cancel();
    final resume = _state.messageId == m.id && _state.position < length;
    _length = length;
    _emit(
      PlaybackState(
        messageId: m.id,
        position: resume ? _state.position : Duration.zero,
        playing: true,
        speed: _state.speed,
      ),
    );
    _timer = Timer.periodic(tick, (_) => _advance());
  }

  void _advance() {
    final next = _state.position + tick * _state.speed;
    if (next >= _length) {
      _timer?.cancel();
      _emit(PlaybackState(speed: _state.speed));
    } else {
      _emit(_state.copyWith(position: next));
    }
  }

  @override
  void pause() {
    _timer?.cancel();
    if (_state.playing) _emit(_state.copyWith(playing: false));
  }

  @override
  void seek(ChatMessage m, double fraction) {
    final length = m.duration;
    if (length == null) return;
    final at = length * fraction.clamp(0.0, 1.0);
    if (_state.messageId == m.id) {
      _emit(_state.copyWith(position: at));
    } else {
      _timer?.cancel();
      _length = length;
      _emit(PlaybackState(messageId: m.id, position: at, speed: _state.speed));
    }
  }

  @override
  void cycleSpeed() {
    final i = playbackSpeeds.indexOf(_state.speed);
    _emit(
      _state.copyWith(speed: playbackSpeeds[(i + 1) % playbackSpeeds.length]),
    );
  }

  @override
  void stop() {
    _timer?.cancel();
    if (_state.messageId != null) _emit(PlaybackState(speed: _state.speed));
  }
}
