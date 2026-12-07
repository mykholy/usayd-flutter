import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_media_picker.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_media_picker_unavailable.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:usayd_flutter/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:usayd_flutter/features/chat/domain/chat_outbox.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';
import 'package:usayd_flutter/features/chat/domain/repositories/chat_repository.dart';
import 'package:usayd_flutter/features/chat/presentation/view_models/thread_view_model.dart';

final _now = DateTime.utc(2026, 12, 1, 15, 55);

final _notIntegrated = throwsA(
  isA<Failure>().having((f) => f.kind, 'kind', FailureKind.notIntegrated),
);

/// Uploads always work; sending fails until [failSend] is false.
class _Repo extends Fake implements ChatRepository {
  int uploads = 0;
  bool failSend = true;
  final sent = <ChatMessage>[];

  @override
  Stream<bool> get connection => Stream.value(true);

  @override
  Future<String> upload(
    String c,
    MessageKind kind,
    AttachmentBody file,
  ) async => 'u${++uploads}';

  @override
  Future<ChatMessage> send(ChatMessage draft) async {
    if (failSend) throw const Failure('SEND_FAILED', code: 500);
    sent.add(draft);
    return draft.copyWith(id: 'm1', seq: 1, status: DeliveryStatus.sent);
  }
}

AttachmentBody? _file(ChatMessage m) =>
    m.body is AttachmentBody ? m.body! as AttachmentBody : null;

void main() {
  test('production: no picker and no upload yet (USYD-768)', () {
    expect(
      const UnavailableChatMediaPicker().pick(MessageKind.image),
      _notIntegrated,
    );
    expect(
      const UnavailableChatMediaPicker().pick(MessageKind.image, camera: true),
      _notIntegrated,
    );
    expect(
      const ChatRepositoryImpl(
        PendingChatRemoteDataSource(),
        UnavailableChatRealtime(),
      ).upload(
        'c',
        MessageKind.file,
        const AttachmentBody(name: 'a', bytes: 1),
      ),
      _notIntegrated,
    );
  });

  test('a failed send keeps its upload: Retry does not upload again', () async {
    final repo = _Repo();
    final outbox = ChatOutbox(repo);
    final draft = outbox.draft(
      'c',
      '',
      _now,
      kind: MessageKind.file,
      body: const AttachmentBody(name: 'a.pdf', bytes: 9),
    );
    outbox.enqueue(draft);
    await pumpEventQueue();
    final failed = outbox.pending('c').single;
    expect(failed.status, DeliveryStatus.failed);
    expect(_file(failed)?.uploadId, 'u1');

    repo.failSend = false;
    outbox.retry(draft.clientId!);
    await pumpEventQueue();
    expect(repo.uploads, 1);
    expect(_file(repo.sent.single)?.uploadId, 'u1');
    expect(outbox.pending('c'), isEmpty);
    await outbox.close();
  });

  group('the thread', () {
    late FixtureScenario scenario;
    late FixtureChatDataSource source;
    late ChatOutbox outbox;
    late ThreadViewModel vm;

    setUp(() {
      scenario = FixtureScenario();
      final clock = FixedClock(_now);
      source = FixtureChatDataSource(scenario, clock, role: () => 'learner');
      final repo = ChatRepositoryImpl(source, source);
      outbox = ChatOutbox(repo);
      vm = ThreadViewModel(repository: repo, outbox: outbox, clock: clock);
    });

    tearDown(() async {
      vm.dispose();
      await outbox.close();
    });

    ChatMessage last() => vm.thread.state.data!.messages.last;

    test('a picked photo shows at once, uploads, then goes out', () async {
      await vm.load('c-maryam');
      final picked = await FixtureChatMediaPicker().pick(MessageKind.image);
      vm.sendMedia(picked!);
      expect(last().kind, MessageKind.image);
      expect(last().status, DeliveryStatus.sending);
      expect(_file(last())?.name, 'IMG_2107.jpg');

      await pumpEventQueue();
      expect(last().status, DeliveryStatus.sent);
      expect(_file(last())?.uploadId, 'upload-1');
      expect(source.actions.uploads.single.name, 'IMG_2107.jpg');
    });

    test('a video keeps its length; a reply carries its quote', () async {
      await vm.load('c-maryam');
      final theirs = vm.thread.state.data!.messages.lastWhere((m) => !m.mine);
      vm.startReply(theirs);
      vm.sendMedia((await FixtureChatMediaPicker().pick(MessageKind.video))!);
      expect(last().duration, const Duration(seconds: 24));
      expect(last().quote?.messageId, theirs.id);
      expect(vm.thread.state.data!.replyTo, isNull);
    });

    test('a failed upload fails the message; Retry uploads it', () async {
      await vm.load('c-maryam');
      scenario.value = FixtureState.error;
      vm.sendMedia((await FixtureChatMediaPicker().pick(MessageKind.file))!);
      await pumpEventQueue();
      expect(last().status, DeliveryStatus.failed);
      expect(source.actions.uploads, isEmpty);

      scenario.value = FixtureState.data;
      vm.retry(last());
      await pumpEventQueue();
      expect(last().status, DeliveryStatus.sent);
      expect(source.actions.uploads, hasLength(1));
    });
  });
}
