import 'package:usayd_flutter/core/common/models/failure.dart';

import '../../domain/chat_recorder.dart';

/// Production until the audio package, the microphone permission text and
/// O-05 consent are approved (USYD-768, `recording_v1`): nothing is
/// recorded, and [start] fails with NOT_INTEGRATED so the composer can say
/// so.
class UnavailableChatRecorder implements ChatRecorder {
  const UnavailableChatRecorder();

  @override
  bool get available => false;

  @override
  Future<void> start() => Future.error(const Failure.notIntegrated());

  @override
  Stream<RecorderLevel> get levels => const Stream.empty();

  @override
  Future<RecordedVoice?> stop() async => null;

  @override
  Future<void> cancel() async {}
}
