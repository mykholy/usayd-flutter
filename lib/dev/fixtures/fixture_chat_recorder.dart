import 'dart:async';
import 'dart:math' as math;

import '../../features/chat/domain/chat_recorder.dart';
import '../../features/chat/domain/entities/chat_entities.dart';

/// SAMPLE recorder for dev builds and tests (USYD-768): no microphone and
/// nothing kept. Every [tick] the clock moves and a speech-like level comes
/// out, so the recording bar behaves as it will with the real recorder.
class FixtureChatRecorder implements ChatRecorder {
  FixtureChatRecorder({this.tick = const Duration(milliseconds: 100)});

  final Duration tick;
  final _levels = StreamController<RecorderLevel>.broadcast(sync: true);
  final _heard = <double>[];
  Duration _elapsed = Duration.zero;
  Timer? _timer;
  int _count = 0;

  /// Recordings started, kept and thrown away (tests).
  int started = 0, kept = 0, dropped = 0;

  @override
  bool get available => true;

  @override
  Stream<RecorderLevel> get levels => _levels.stream;

  @override
  Future<void> start() async {
    _timer?.cancel();
    _heard.clear();
    _elapsed = Duration.zero;
    started++;
    _timer = Timer.periodic(tick, (_) => _hear());
  }

  void _hear() {
    _elapsed += tick;
    final i = _heard.length;
    // Phrases that swell and fade, with a short pause every two seconds.
    final level = i % 20 >= 17
        ? 0.06
        : 0.3 + 0.55 * math.sin(i * 0.45).abs() * (0.6 + 0.4 * (i % 3) / 2);
    _heard.add(level);
    _levels.add((elapsed: _elapsed, level: level));
  }

  @override
  Future<RecordedVoice?> stop() async {
    if (_timer == null) return null;
    _timer!.cancel();
    _timer = null;
    kept++;
    final n = ++_count;
    return (
      file: AttachmentBody(
        name: 'voice-$n.m4a',
        // About 32 kbit/s.
        bytes: _elapsed.inMilliseconds * 4,
        mime: 'audio/mp4',
        localPath: 'sample://voice-$n.m4a',
      ),
      length: _elapsed,
      waveform: VoiceRules.waveform(_heard),
    );
  }

  @override
  Future<void> cancel() async {
    if (_timer == null) return;
    _timer!.cancel();
    _timer = null;
    dropped++;
  }
}
