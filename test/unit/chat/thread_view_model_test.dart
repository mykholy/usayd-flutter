import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:usayd_flutter/features/chat/domain/chat_outbox.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';
import 'package:usayd_flutter/features/chat/presentation/view_models/thread_view_model.dart';

final _now = DateTime.utc(2026, 12, 1, 15, 55);

/// The simulated socket's link, switchable by the test.
class _Link {
  bool online = true;
  final _changes = StreamController<bool>.broadcast();

  ChatLink get link => (online: () => online, changes: () => _changes.stream);

  void set(bool value) {
    online = value;
    _changes.add(value);
  }
}

void main() {
  group('ChatOutbox', () {
    late _Link link;
    late FixtureScenario scenario;
    late FixtureChatDataSource source;
    late ChatOutbox outbox;
    late List<ChatMessage> updates;

    setUp(() {
      link = _Link();
      scenario = FixtureScenario();
      source = FixtureChatDataSource(
        scenario,
        FixedClock(_now),
        role: () => 'learner',
        link: link.link,
      );
      outbox = ChatOutbox(ChatRepositoryImpl(source, source));
      updates = [];
      outbox.updates.listen(updates.add);
    });

    tearDown(() => outbox.close());

    ChatMessage draft(String text) => outbox.draft('c-maryam', text, _now);

    test('offline: waits, then goes out in order on reconnect', () async {
      link.online = false;
      outbox
        ..enqueue(draft('one'))
        ..enqueue(draft('two'));
      await pumpEventQueue();
      expect(outbox.pending('c-maryam').map((m) => m.status), [
        DeliveryStatus.sending,
        DeliveryStatus.sending,
      ]);

      link.set(true);
      await pumpEventQueue();
      expect(outbox.pending('c-maryam'), isEmpty);
      final confirmed = updates.where((m) => !m.pending).toList();
      expect(confirmed.map((m) => (m.text, m.seq)), [('one', 17), ('two', 18)]);
      expect(confirmed.every((m) => m.status == DeliveryStatus.sent), isTrue);
    });

    test('refused: failed until Retry', () async {
      scenario.value = FixtureState.error;
      final message = draft('hello');
      outbox.enqueue(message);
      await pumpEventQueue();
      expect(outbox.pending('c-maryam').single.status, DeliveryStatus.failed);

      scenario.value = FixtureState.data;
      outbox.retry(message.clientId!);
      await pumpEventQueue();
      expect(outbox.pending('c-maryam'), isEmpty);
      expect(updates.map((m) => m.status), [
        DeliveryStatus.sending,
        DeliveryStatus.failed,
        DeliveryStatus.sending,
        DeliveryStatus.sent,
      ]);
    });

    test('a resend of the same message is not duplicated', () async {
      final message = draft('once');
      final repo = ChatRepositoryImpl(source, source);
      final first = await repo.send(message);
      final again = await repo.send(message);
      expect(again.id, first.id);
      final page = await source.messages('c-maryam');
      expect(page.messages.where((m) => m.text == 'once'), hasLength(1));
    });
  });

  group('ThreadViewModel', () {
    late _Link link;
    late FixtureScenario scenario;
    late FixtureChatDataSource source;
    late ChatOutbox outbox;
    late ThreadViewModel vm;

    setUp(() {
      link = _Link();
      scenario = FixtureScenario();
      source = FixtureChatDataSource(
        scenario,
        FixedClock(_now),
        role: () => 'learner',
        link: link.link,
      );
      final repo = ChatRepositoryImpl(source, source);
      outbox = ChatOutbox(repo);
      vm = ThreadViewModel(
        repository: repo,
        outbox: outbox,
        clock: FixedClock(_now),
      );
    });

    tearDown(() async {
      vm.dispose();
      await outbox.close();
    });

    test('opens on the latest page and reads it', () async {
      await vm.load('c-abdelrahman');
      final t = vm.thread.state.data!;
      expect(t.messages, hasLength(30));
      expect(t.unreadAtOpen, 2);
      expect(t.conversation.unread, 0);
      expect(t.conversation.nextLesson, isNotNull);
      expect(source.readReceipts.single, ('c-abdelrahman', 42));

      await vm.loadOlder();
      expect(vm.thread.state.data!.messages, hasLength(42));
      expect(vm.thread.state.data!.hasMore, isFalse);
    });

    test('a read conversation sends no receipt', () async {
      await vm.load('c-maryam');
      expect(source.readReceipts, isEmpty);
    });

    test('send: shows at once, then ticks, typing and the answer', () {
      fakeAsync((async) {
        unawaited(vm.load('c-maryam'));
        async.flushMicrotasks();
        vm.send('  السلام عليكم  ');
        final mine = vm.thread.state.data!.messages.last;
        expect(
          (mine.text, mine.status),
          ('السلام عليكم', DeliveryStatus.sending),
        );

        async.flushMicrotasks();
        expect(vm.thread.state.data!.messages.last.status, DeliveryStatus.sent);
        async.elapse(const Duration(seconds: 1));
        expect(
          vm.thread.state.data!.messages.last.status,
          DeliveryStatus.delivered,
        );
        async.elapse(const Duration(milliseconds: 1500));
        final t = vm.thread.state.data!;
        expect(t.messages.last.status, DeliveryStatus.read);
        expect(t.conversation.typing, isTrue);

        async.elapse(const Duration(seconds: 3));
        final answered = vm.thread.state.data!;
        expect(answered.messages.last.mine, isFalse);
        expect(answered.conversation.typing, isFalse);
        expect(source.readReceipts.last.$2, answered.messages.last.seq);
        expect(
          answered.messages.where((m) => m.text == 'السلام عليكم'),
          hasLength(1),
        );
        vm.dispose();
        unawaited(outbox.close());
        async.flushMicrotasks();
      });
    });

    test('offline: queued with a clock, sent when back', () async {
      link.online = false;
      await vm.load('c-maryam');
      expect(vm.thread.state.data!.online, isFalse);
      vm.send('later');
      await pumpEventQueue();
      expect(
        vm.thread.state.data!.messages.last.status,
        DeliveryStatus.sending,
      );

      link.set(true);
      await pumpEventQueue();
      final t = vm.thread.state.data!;
      expect(t.online, isTrue);
      expect(
        (t.messages.last.text, t.messages.last.status),
        ('later', DeliveryStatus.sent),
      );
    });

    test('failed, then Retry', () async {
      await vm.load('c-maryam');
      scenario.value = FixtureState.error;
      vm.send('oops');
      await pumpEventQueue();
      final failed = vm.thread.state.data!.messages.last;
      expect(failed.status, DeliveryStatus.failed);

      scenario.value = FixtureState.data;
      vm.retry(failed);
      await pumpEventQueue();
      expect(vm.thread.state.data!.messages.last.status, DeliveryStatus.sent);
    });

    test('typing: starts once, stops when idle, cleared or sent', () {
      fakeAsync((async) {
        unawaited(vm.load('c-maryam'));
        async.flushMicrotasks();
        vm
          ..composing('a')
          ..composing('ab');
        expect(source.typingSent, [('c-maryam', true)]);
        async.elapse(ThreadViewModel.typingIdle);
        expect(source.typingSent.last, ('c-maryam', false));

        vm
          ..composing('abc')
          ..composing('');
        expect(source.typingSent.last, ('c-maryam', false));
        vm
          ..composing('hi')
          ..send('hi');
        expect(source.typingSent, hasLength(6));
        expect(source.typingSent.last, ('c-maryam', false));
        vm.dispose();
        unawaited(outbox.close());
        async.flushMicrotasks();
      });
    });

    test('a failed older page waits before asking again', () async {
      final clock = _StepClock(_now);
      final paged = ThreadViewModel(
        repository: ChatRepositoryImpl(source, source),
        outbox: outbox,
        clock: clock,
      );
      addTearDown(paged.dispose);
      await paged.load('c-abdelrahman');
      List<ChatMessage> messages() => paged.thread.state.data!.messages;

      scenario.value = FixtureState.error;
      await paged.loadOlder();
      expect(paged.thread.state.data!.loadingOlder, isFalse);
      scenario.value = FixtureState.data;
      await paged.loadOlder();
      expect(messages(), hasLength(30), reason: 'too soon after the failure');

      clock.at = _now.add(ThreadViewModel.olderRetryAfter);
      await paged.loadOlder();
      expect(messages(), hasLength(42));
    });

    test('errors show the error state', () async {
      scenario.value = FixtureState.error;
      await vm.load('c-maryam');
      expect(vm.thread.state.responseError, isNotNull);
    });
  });
}

/// A clock the test moves by hand.
class _StepClock implements Clock {
  _StepClock(this.at);

  DateTime at;

  @override
  DateTime nowUtc() => at;
}
