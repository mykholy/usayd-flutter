import 'entities/chat_entities.dart';

/// The speeds the speed button goes through, in order (USYD-768).
const playbackSpeeds = [1.0, 1.5, 2.0];

/// What the one shared player is doing: which message, where, at what
/// speed. Playing a message stops any other.
class PlaybackState {
  const PlaybackState({
    this.messageId,
    this.position = Duration.zero,
    this.playing = false,
    this.speed = 1,
  });

  /// The message playing or paused; null when nothing is.
  final String? messageId;
  final Duration position;
  final bool playing;
  final double speed;

  /// This state as [m] sees it: its own, or at rest at the current speed.
  PlaybackState of(ChatMessage m) =>
      messageId == m.id ? this : PlaybackState(speed: speed);

  /// How far through [length] it is, from 0 to 1.
  double progress(Duration length) => length <= Duration.zero
      ? 0
      : (position.inMilliseconds / length.inMilliseconds).clamp(0, 1);

  PlaybackState copyWith({Duration? position, bool? playing, double? speed}) =>
      PlaybackState(
        messageId: messageId,
        position: position ?? this.position,
        playing: playing ?? this.playing,
        speed: speed ?? this.speed,
      );

  @override
  bool operator ==(Object other) =>
      other is PlaybackState &&
      other.messageId == messageId &&
      other.position == position &&
      other.playing == playing &&
      other.speed == speed;

  @override
  int get hashCode => Object.hash(messageId, position, playing, speed);
}

/// Plays voice notes and recitations (USYD-768). Production has no player
/// until the audio package and the signed media URLs are approved, so
/// [play] fails with NOT_INTEGRATED there. Dev builds simulate playback.
abstract interface class ChatPlayback {
  PlaybackState get state;

  /// Every change of [state], including the position while playing.
  Stream<PlaybackState> get changes;

  /// Plays [m] from where it was paused, or from the start. Any other
  /// message stops. At the end it goes back to rest.
  Future<void> play(ChatMessage m);

  void pause();

  /// Moves [m] to [fraction] (0–1) of its length, playing or not.
  void seek(ChatMessage m, double fraction);

  /// The next of [playbackSpeeds], for whatever plays next too.
  void cycleSpeed();

  /// Back to rest, keeping the speed: the thread closed.
  void stop();
}
