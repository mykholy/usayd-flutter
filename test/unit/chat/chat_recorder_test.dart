import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_recorder.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_recorder_unavailable.dart';
import 'package:usayd_flutter/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:usayd_flutter/features/chat/domain/chat_outbox.dart';
import 'package:usayd_flutter/features/chat/domain/chat_recorder.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';
import 'package:usayd_flutter/features/chat/presentation/view_models/thread_view_model.dart';

final _now = DateTime.utc(2026, 12, 1, 15, 55);

const _voice = (
  file: AttachmentBody(
    name: 'voice-1.m4a',
    bytes: 12000,
    mime: 'audio/mp4',
    localPath: 'sample://voice-1.m4a',
  ),
  length: Duration(seconds: 3),
  waveform: [0.2, 0.8, 0.5],
);

AudioBody? _audio(ChatMessage m) =>
    m.body is AudioBody ? m.body! as AudioBody : null;

void main() {
  test('production: no recorder yet (USYD-768, recording_v1)', () async {
    const recorder = UnavailableChatRecorder();
    expect(recorder.available, isFalse);
    await expectLater(
      recorder.start(),
      throwsA(
        isA<Failure>().having((f) => f.kind, 'kind', FailureKind.notIntegrated),
      ),
    );
    expect(await recorder.stop(), isNull);
  });

  test('a waveform keeps the loudest moment of each stretch', () {
    expect(VoiceRules.waveform([0.2, 1.4, -1]), [0.2, 1.0, 0.0]);
    final levels = List.filled(480, 0.1)..[245] = 0.9;
    final bars = VoiceRules.waveform(levels);
    expect(bars, hasLength(VoiceRules.bars));
    expect(bars[24], 0.9, reason: 'levels 240–249 make bar 24');
    expect(bars.where((b) => b == 0.1), hasLength(VoiceRules.bars - 1));
  });

  test('the sample recorder hears ten levels a second; Delete keeps none', () {
    fakeAsync((async) {
      final recorder = FixtureChatRecorder();
      final heard = <RecorderLevel>[];
      recorder.levels.listen(heard.add);
      RecordedVoice? voice;
      recorder.start().then((_) {});
      async.elapse(const Duration(milliseconds: 2500));
      recorder.stop().then((v) => voice = v);
      async.flushMicrotasks();

      expect(heard, hasLength(25));
      expect(heard.last.elapsed, const Duration(milliseconds: 2500));
      expect(heard.every((h) => h.level > 0 && h.level <= 1), isTrue);
      expect(voice!.length, const Duration(milliseconds: 2500));
      expect(voice!.waveform, hasLength(25));
      expect(voice!.file.mime, 'audio/mp4');
      expect(voice!.file.bytes, 10000);

      recorder.start().then((_) {});
      async.elapse(const Duration(seconds: 1));
      recorder.cancel().then((_) {});
      async.elapse(const Duration(seconds: 1));
      expect(heard, hasLength(35), reason: 'nothing after Delete');
      expect((recorder.kept, recorder.dropped), (1, 1));
    });
  });

  group('the thread', () {
    late FixtureChatDataSource source;
    late ChatOutbox outbox;
    late ThreadViewModel vm;

    setUp(() {
      final clock = FixedClock(_now);
      source = FixtureChatDataSource(
        FixtureScenario(),
        clock,
        role: () => 'learner',
      );
      final repo = ChatRepositoryImpl(source, source);
      outbox = ChatOutbox(repo);
      vm = ThreadViewModel(repository: repo, outbox: outbox, clock: clock);
    });

    tearDown(() async {
      vm.dispose();
      await outbox.close();
    });

    ChatMessage last() => vm.thread.state.data!.messages.last;

    test('a voice note shows at once, uploads, then goes out', () async {
      await vm.load('c-maryam');
      vm.sendVoice(_voice);
      expect(last().kind, MessageKind.voice);
      expect(last().status, DeliveryStatus.sending);
      expect(last().duration, const Duration(seconds: 3));
      expect(_audio(last())?.waveform, [0.2, 0.8, 0.5]);

      await pumpEventQueue();
      expect(last().status, DeliveryStatus.sent);
      expect(_audio(last())?.file?.uploadId, 'upload-1');
      expect(_audio(last())?.waveform, [0.2, 0.8, 0.5]);
      expect(source.actions.uploads.single.name, 'voice-1.m4a');
    });

    test('while replying, the voice note is the reply', () async {
      await vm.load('c-maryam');
      final theirs = vm.thread.state.data!.messages.lastWhere((m) => !m.mine);
      vm.startReply(theirs);
      vm.sendVoice(_voice);
      expect(last().quote?.messageId, theirs.id);
      expect(vm.thread.state.data!.replyTo, isNull);
    });
  });
}
