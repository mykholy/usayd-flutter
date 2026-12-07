import 'dart:math' as math;

import 'entities/chat_entities.dart';

/// A moment of a recording: how long it has run and how loud it is now
/// (0–1).
typedef RecorderLevel = ({Duration elapsed, double level});

/// A voice note just recorded: my file on this device, its length and its
/// loudness for the waveform.
typedef RecordedVoice = ({
  AttachmentBody file,
  Duration length,
  List<double> waveform,
});

/// Records voice notes (USYD-768), behind `recording_v1` (O-05).
///
/// Production has no recorder until the audio package, the microphone
/// permission text and O-05 consent are approved: [available] is false
/// there and [start] fails with NOT_INTEGRATED. A real recorder is bound
/// only with `recording_v1` on. Dev builds simulate one without the
/// microphone: nothing is heard or kept.
abstract interface class ChatRecorder {
  bool get available;

  /// Starts recording, after the microphone permission. Fails with a
  /// `Failure` when it cannot.
  Future<void> start();

  /// While recording, about ten times a second.
  Stream<RecorderLevel> get levels;

  /// Stops; the recording, or null when nothing was recorded.
  Future<RecordedVoice?> stop();

  /// Stops and throws the recording away.
  Future<void> cancel();
}

/// What a voice note may be (USYD-768).
abstract final class VoiceRules {
  /// Shorter than this is a slip of the finger: it is not sent.
  static const shortest = Duration(seconds: 1);

  /// PROVISIONAL: the app stops here and sends what it has. The real limit
  /// belongs to the upload contract (USYD-757).
  static const longest = Duration(minutes: 5);

  /// The bars a voice note's waveform keeps.
  static const bars = 48;

  /// [levels] (0–1, oldest first) as at most [bars] bars: each bar is the
  /// loudest moment of its stretch, so short peaks are not lost.
  static List<double> waveform(List<double> levels) {
    if (levels.length <= bars) return [for (final l in levels) _clamp(l)];
    // More levels than bars, so every stretch holds at least one.
    final n = levels.length;
    return [
      for (var i = 0; i < bars; i++)
        _clamp(
          levels.sublist(i * n ~/ bars, (i + 1) * n ~/ bars).reduce(math.max),
        ),
    ];
  }

  static double _clamp(double l) => l.clamp(0.0, 1.0);
}
