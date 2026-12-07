import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:usayd_flutter/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';
import 'package:usayd_flutter/features/chat/domain/thread_rules.dart';

final _now = DateTime.utc(2026, 12, 1, 15, 55);

ChatMessage _m(
  int seq, {
  bool mine = false,
  Duration ago = Duration.zero,
  MessageKind kind = MessageKind.text,
  DeliveryStatus status = DeliveryStatus.sent,
  String? clientId,
}) => ChatMessage(
  id: seq < 0 ? clientId! : 'm$seq',
  clientId: clientId,
  conversationId: 'c',
  mine: mine,
  kind: kind,
  sentAt: _now.subtract(ago),
  seq: seq,
  status: status,
);

bool _sameUtcDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String _describe(ThreadItem item) => switch (item) {
  ThreadDay() => 'day',
  ThreadNewMessages(:final count) => 'new $count',
  ThreadBubble(:final message, :final first, :final last) =>
    '${message.id}${first ? ' first' : ''}${last ? ' last' : ''}',
  ThreadNotice(:final message) => 'notice ${message.id}',
  ThreadTyping() => 'typing',
};

/// My message before the server confirms it.
ChatMessage _draft(String conversation) => ChatMessage(
  id: 'local-1',
  clientId: 'local-1',
  conversationId: conversation,
  mine: true,
  kind: MessageKind.text,
  sentAt: _now,
  seq: -1,
  text: 'hi',
  status: DeliveryStatus.sending,
);

void main() {
  group('ThreadRules', () {
    test('receipts only move forward; only sending fails', () {
      const sending = DeliveryStatus.sending;
      const sent = DeliveryStatus.sent;
      const delivered = DeliveryStatus.delivered;
      const read = DeliveryStatus.read;
      const failed = DeliveryStatus.failed;
      expect(ThreadRules.advance(sending, sent), sent);
      expect(ThreadRules.advance(read, delivered), read);
      expect(ThreadRules.advance(sent, failed), sent);
      expect(ThreadRules.advance(sending, failed), failed);
      expect(ThreadRules.advance(failed, sending), sending, reason: 'retry');
      expect(ThreadRules.advance(failed, sent), sent, reason: 'a late ack');
      expect(ThreadRules.advance(delivered, sending), delivered);
    });

    test('merge: by id or client id; seq order, then pending as sent', () {
      final a = _m(
        -1,
        mine: true,
        clientId: 'x',
        status: DeliveryStatus.sending,
      );
      final b = _m(
        -1,
        mine: true,
        clientId: 'y',
        status: DeliveryStatus.sending,
      );
      var all = ThreadRules.merge([_m(2), _m(1)], [a, b]);
      expect(all.map((m) => m.id), ['m1', 'm2', 'x', 'y']);

      final confirmed = ChatMessage(
        id: 'm3',
        clientId: 'x',
        conversationId: 'c',
        mine: true,
        kind: MessageKind.text,
        sentAt: _now,
        seq: 3,
      );
      all = ThreadRules.merge(all, [confirmed]);
      expect(all.map((m) => m.id), ['m1', 'm2', 'm3', 'y']);

      all = ThreadRules.receipt(all, 'm3', DeliveryStatus.read);
      all = ThreadRules.merge(all, [confirmed]);
      expect(all[2].status, DeliveryStatus.read, reason: 'a late echo');
    });

    test('a receipt covers my earlier messages, not pending ones', () {
      final all = [
        _m(1, mine: true),
        _m(2),
        _m(3, mine: true, status: DeliveryStatus.delivered),
        _m(-1, mine: true, clientId: 'p', status: DeliveryStatus.sending),
      ];
      final read = ThreadRules.receipt(all, 'm3', DeliveryStatus.read);
      expect(read.map((m) => m.status), [
        DeliveryStatus.read,
        DeliveryStatus.sent,
        DeliveryStatus.read,
        DeliveryStatus.sending,
      ]);
      expect(ThreadRules.receipt(all, 'nope', DeliveryStatus.read), all);
    });

    test('items: days, runs, notices, new line and typing, newest first', () {
      final messages = [
        _m(1, ago: const Duration(days: 1, minutes: 10)),
        _m(2, ago: const Duration(days: 1, minutes: 8)),
        _m(3, mine: true, ago: const Duration(minutes: 50)),
        _m(4, mine: true, ago: const Duration(minutes: 30)),
        _m(5, kind: MessageKind.system, ago: const Duration(minutes: 20)),
        _m(6, ago: const Duration(minutes: 12)),
        _m(7, ago: const Duration(minutes: 11)),
        _m(8, ago: const Duration(minutes: 10)),
      ];
      final rows = ThreadRules.items(
        messages,
        sameDay: _sameUtcDay,
        unread: 2,
        typing: true,
      );
      expect(rows.reversed.map(_describe), [
        'day',
        'm1 first',
        'm2 last',
        'day',
        'm3 first last',
        'm4 first last',
        'notice m5',
        'm6 first last',
        'new 2',
        'm7 first',
        'm8 last',
        'typing',
      ]);
    });

    test('direction from the first strong letter', () {
      expect(ThreadRules.isRtl('السلام عليكم'), isTrue);
      expect(ThreadRules.isRtl('Got it — شكرًا'), isFalse);
      expect(ThreadRules.isRtl('١٢ hello'), isFalse, reason: 'digits are weak');
      expect(ThreadRules.isRtl('«الملك» 1–10'), isTrue);
      expect(ThreadRules.isRtl('👍 42'), isNull);
    });
  });

  group('sample threads', () {
    test(
      'pages of 30, oldest first, ending with the inbox last message',
      () async {
        var role = 'teacher';
        final source = FixtureChatDataSource(
          FixtureScenario(),
          FixedClock(_now),
          role: () => role,
        );
        for (final r in ['teacher', 'learner']) {
          role = r;
          for (final c in await source.conversations()) {
            final page = await source.messages(c.id);
            final seqs = page.messages.map((m) => m.seq).toList();
            expect(seqs, [for (var i = seqs.first; i <= seqs.last; i++) i]);
            expect(seqs.last, c.lastMessage!.seq);
            final times = page.messages.map((m) => m.sentAt).toList();
            expect(times, [...times]..sort(), reason: '${c.id} in time order');
          }
        }
        final first = await source.messages('c-abdelrahman');
        expect((first.messages.length, first.hasMore), (30, true));
        final older = await source.messages(
          'c-abdelrahman',
          beforeSeq: first.messages.first.seq,
        );
        expect((older.messages.length, older.hasMore), (12, false));
        expect(older.messages.first.seq, 1);
      },
    );

    test('the peer receives, reads, types and answers', () {
      fakeAsync((async) {
        final source = FixtureChatDataSource(
          FixtureScenario(),
          FixedClock(_now),
          role: () => 'learner',
        );
        final seen = <ChatEvent>[];
        final sub = source.events
            .where((e) => e.conversationId == 'c-maryam')
            .listen(seen.add);
        unawaited(ChatRepositoryImpl(source, source).send(_draft('c-maryam')));
        async.elapse(const Duration(seconds: 6));
        expect(seen.map(_event), [
          'message mine',
          'delivered',
          'read',
          'typing',
          'message theirs',
        ]);
        unawaited(sub.cancel());
        async.flushMicrotasks();
        expect(async.pendingTimers, isEmpty);
      });
    });

    test('offline: send fails with Failure.offline', () async {
      final source = FixtureChatDataSource(
        FixtureScenario(),
        FixedClock(_now),
        role: () => 'learner',
        link: (online: () => false, changes: Stream<bool>.empty),
      );
      await expectLater(
        ChatRepositoryImpl(source, source).send(_draft('c-maryam')),
        throwsA(
          isA<Failure>().having((f) => f.kind, 'kind', FailureKind.offline),
        ),
      );
    });
  });

  test('production: no thread, no socket, nothing sent', () async {
    const repo = ChatRepositoryImpl(
      PendingChatRemoteDataSource(),
      UnavailableChatRealtime(),
    );
    final notIntegrated = throwsA(
      isA<Failure>().having((f) => f.kind, 'kind', FailureKind.notIntegrated),
    );
    await expectLater(repo.conversation('c'), notIntegrated);
    await expectLater(repo.messages('c'), notIntegrated);
    await expectLater(repo.send(_m(1)), notIntegrated);
    await expectLater(repo.editMessage('c', 'm', 'نص'), notIntegrated);
    await expectLater(
      repo.deleteMessage('c', 'm', everyone: true),
      notIntegrated,
    );
    await expectLater(repo.react('c', 'm', ChatReaction.heart), notIntegrated);
    await expectLater(repo.reportMessage('c', 'm'), notIntegrated);
    expect(await repo.connection.first, isFalse);
  });
}

String _event(ChatEvent e) => switch (e) {
  MessageReceived(:final message) =>
    'message ${message.mine ? 'mine' : 'theirs'}',
  MessageStatusChanged(:final status) => status.name,
  TypingChanged() => 'typing',
  PresenceChanged() => 'presence',
  ConversationRead() => 'read receipt',
  MessageUpdated() => 'updated',
};
