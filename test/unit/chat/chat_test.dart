import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/app/router/route_guard.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/core/config/feature_flags.dart';
import 'package:usayd_flutter/core/config/interface_mode.dart';
import 'package:usayd_flutter/core/contracts/user_profile.dart';
import 'package:usayd_flutter/core/routing/app_route.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/auth/presentation/cubits/session_cubit.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:usayd_flutter/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';
import 'package:usayd_flutter/features/chat/domain/inbox_rules.dart';
import 'package:usayd_flutter/features/chat/presentation/view_models/inbox_view_model.dart';

final _now = DateTime.utc(2026, 12, 1, 15, 55);

ChatMessage _msg(
  String conversation, {
  Duration ago = Duration.zero,
  bool mine = false,
  String text = '',
  int seq = 1,
  DeliveryStatus status = DeliveryStatus.sent,
}) => ChatMessage(
  id: '$conversation-$seq',
  conversationId: conversation,
  mine: mine,
  kind: MessageKind.text,
  sentAt: _now.subtract(ago),
  seq: seq,
  text: text,
  status: status,
);

Conversation _conv(
  String id, {
  String name = 'x',
  Duration? ago,
  String text = '',
  bool pinned = false,
  bool muted = false,
  int unread = 0,
  bool markedUnread = false,
}) => Conversation(
  id: id,
  peer: ChatPerson(id: 'p-$id', name: name),
  lastMessage: ago == null ? null : _msg(id, ago: ago, text: text),
  pinned: pinned,
  muted: muted,
  unread: unread,
  markedUnread: markedUnread,
);

List<String> _ids(List<Conversation> all) => [for (final c in all) c.id];

SessionValue _signedIn(String role) => SessionValue(
  status: SessionStatus.signedIn,
  user: UserProfile(
    id: 1,
    name: 'n',
    email: 'e',
    locale: 'ar',
    country: 'SA',
    timezone: 'Asia/Riyadh',
    status: 'active',
    role: role,
  ),
);

FixtureChatDataSource _source({
  FixtureScenario? scenario,
  String Function()? role,
}) => FixtureChatDataSource(
  scenario ?? FixtureScenario(),
  FixedClock(_now),
  role: role ?? () => 'learner',
);

void main() {
  group('InboxRules', () {
    final all = [
      _conv('old', ago: const Duration(days: 3)),
      _conv('none'),
      _conv('new', ago: const Duration(minutes: 1)),
      _conv('pin', ago: const Duration(days: 9), pinned: true),
    ];

    test('pinned first, then most recent; no messages last', () {
      expect(_ids(InboxRules.arrange(all)), ['pin', 'new', 'old', 'none']);
    });

    test('filters: unread includes marked unread; pinned', () {
      final list = [
        _conv('a', ago: Duration.zero, unread: 2),
        _conv('b', ago: Duration.zero, markedUnread: true),
        _conv('c', ago: Duration.zero, pinned: true),
      ];
      expect(
        _ids(InboxRules.arrange(list, filter: InboxFilter.unread)),
        unorderedEquals(['a', 'b']),
      );
      expect(_ids(InboxRules.arrange(list, filter: InboxFilter.pinned)), ['c']);
    });

    test('search ignores diacritics, letter variants and case', () {
      final list = [
        _conv('t', name: 'عبد الرحمن السيد', ago: Duration.zero),
        _conv('m', name: 'مريم', ago: Duration.zero, text: 'أحسنتَ يا يوسف'),
        _conv('k', name: 'Khaled', ago: Duration.zero, text: 'Al-Mulk 1–10'),
      ];
      List<String> find(String q) => _ids(InboxRules.arrange(list, query: q));
      expect(find('الرحمن'), ['t']);
      expect(find('مَرْيَم'), ['m']);
      expect(find('احسنت'), ['m'], reason: 'أ → ا, tashkeel stripped');
      expect(find('AL-MULK'), ['k']);
      expect(find('  '), hasLength(3));
      expect(find('غير موجود'), isEmpty);
    });

    test('the badge counts unread messages outside muted conversations', () {
      expect(
        InboxRules.unreadTotal([
          _conv('a', unread: 2),
          _conv('b', unread: 5, muted: true),
          _conv('c', markedUnread: true),
        ]),
        2,
      );
    });

    test('events: a message raises unread and ends typing', () {
      var list = [_conv('a', ago: const Duration(hours: 1))];
      list = InboxRules.apply(list, const TypingChanged('a', typing: true));
      expect(list.single.typing, isTrue);
      list = InboxRules.apply(list, MessageReceived(_msg('a', seq: 2)));
      expect(list.single.unread, 1);
      expect(list.single.typing, isFalse);
      expect(list.single.lastMessage!.seq, 2);
      list = InboxRules.apply(list, MessageReceived(_msg('a', mine: true)));
      expect(list.single.unread, 1, reason: 'my own message is not unread');
    });

    test('events: status applies to the matching last message only', () {
      final list = [
        Conversation(
          id: 'a',
          peer: const ChatPerson(id: 'p', name: 'p'),
          lastMessage: _msg('a', mine: true, seq: 4),
        ),
      ];
      final stale = InboxRules.apply(
        list,
        const MessageStatusChanged('a', 'a-3', DeliveryStatus.read),
      );
      expect(stale.single.lastMessage!.status, DeliveryStatus.sent);
      final read = InboxRules.apply(
        list,
        const MessageStatusChanged('a', 'a-4', DeliveryStatus.read),
      );
      expect(read.single.lastMessage!.status, DeliveryStatus.read);
      final online = InboxRules.apply(
        list,
        const PresenceChanged('a', Presence(online: true)),
      );
      expect(online.single.presence.online, isTrue);
      expect(
        InboxRules.apply(list, const TypingChanged('zzz', typing: true)),
        list,
        reason: 'other conversations are untouched',
      );
    });
  });

  group('sample realtime', () {
    test('plays only while listened and resumes where it stopped', () {
      fakeAsync((async) {
        final source = _source();
        final seen = <ChatEvent>[];
        var sub = source.events.listen(seen.add);
        async.elapse(const Duration(seconds: 3));
        expect(seen.single, isA<TypingChanged>());
        unawaited(sub.cancel());
        async.elapse(const Duration(minutes: 1));
        expect(seen, hasLength(1), reason: 'nothing while nobody listens');
        expect(async.pendingTimers, isEmpty);

        sub = source.events.listen(seen.add);
        async.elapse(const Duration(seconds: 30));
        expect(seen.map((e) => e.runtimeType), [
          TypingChanged,
          MessageReceived,
          PresenceChanged,
          MessageStatusChanged,
        ]);
        expect(async.pendingTimers, isEmpty, reason: 'the script is finite');
        unawaited(sub.cancel());
      });
    });

    test('state stays for the session: read receipts and changes', () async {
      final source = _source();
      final before = await source.conversations();
      final first = before.firstWhere((c) => c.unread > 0);
      source.markRead(first.id, first.lastMessage!.seq);
      await source.updateConversation(first.id, muted: true);
      final same = (await source.conversations()).firstWhere(
        (c) => c.id == first.id,
      );
      expect(same.unread, 0);
      expect(same.muted, isTrue);
      expect(source.readReceipts.single, (first.id, first.lastMessage!.seq));
    });

    test('teachers see their learners', () async {
      var role = 'learner';
      final source = _source(role: () => role);
      final learner = await source.conversations();
      role = 'teacher';
      final teacher = await source.conversations();
      expect(learner.every((c) => c.peer.role != null), isTrue);
      expect(teacher.every((c) => c.peer.role == null), isTrue);
    });

    test('nothing plays in a non-data scenario', () {
      fakeAsync((async) {
        final source = _source(
          scenario: FixtureScenario()..value = FixtureState.error,
        );
        final seen = <ChatEvent>[];
        final sub = source.events.listen(seen.add);
        async.elapse(const Duration(minutes: 1));
        expect(seen, isEmpty);
        unawaited(sub.cancel());
      });
    });
  });

  group('production', () {
    test('no fabricated chat: NOT_INTEGRATED and no events', () async {
      const repo = ChatRepositoryImpl(
        PendingChatRemoteDataSource(),
        UnavailableChatRealtime(),
      );
      await expectLater(
        repo.conversations(),
        throwsA(
          isA<Failure>().having(
            (f) => f.kind,
            'kind',
            FailureKind.notIntegrated,
          ),
        ),
      );
      await expectLater(
        repo.updateConversation('a', pinned: true),
        throwsA(isA<Failure>()),
      );
      expect(await repo.events.isEmpty, isTrue);
    });

    test('chatV1 is off by default and on in design preview', () {
      expect(const FeatureFlags().chatV1, isFalse);
      expect(const FeatureFlags.designPreview().chatV1, isTrue);
    });

    test('Kids mode never reaches the chat (USYD-31)', () {
      final learner = _signedIn('learner');
      for (final path in [AppRoute.messages, AppRoute.chatThread('c-1')]) {
        expect(
          RouteGuard.evaluate(path, learner, mode: InterfaceMode.pro),
          isNull,
        );
        expect(
          RouteGuard.evaluate(path, learner, mode: InterfaceMode.kids),
          AppRoute.kidsToday,
        );
        expect(
          RouteGuard.evaluate(
            path,
            _signedIn('teacher'),
            mode: InterfaceMode.pro,
          ),
          isNull,
        );
      }
    });
  });

  group('InboxViewModel', () {
    late FixtureScenario scenario;
    late FixtureChatDataSource source;
    late ChatUnreadBadge badge;
    late InboxViewModel vm;

    setUp(() {
      scenario = FixtureScenario();
      source = _source(scenario: scenario);
      final repo = ChatRepositoryImpl(source, source);
      badge = ChatUnreadBadge(repo);
      vm = InboxViewModel(repository: repo, badge: badge);
    });

    tearDown(() {
      vm.dispose();
      unawaited(badge.close());
    });

    Conversation byId(String id) =>
        vm.conversations.state.data!.firstWhere((c) => c.id == id);

    test('loads, sets the badge and filters', () async {
      await vm.load();
      expect(vm.conversations.state.data, hasLength(4));
      expect(badge.state.data, 2, reason: 'muted unread excluded');
      vm.selectFilter(InboxFilter.unread);
      expect(_ids(vm.visible(vm.conversations.state.data!)), [
        'c-abdelrahman',
        'c-khaled',
      ]);
      vm
        ..search('فاطمة')
        ..selectFilter(InboxFilter.all);
      expect(_ids(vm.visible(vm.conversations.state.data!)), ['c-fatima']);
    });

    test('opening reads up to the last message and clears the badge', () async {
      await vm.load();
      vm.open(byId('c-abdelrahman'));
      await Future<void>.delayed(Duration.zero);
      expect(byId('c-abdelrahman').unread, 0);
      expect(source.readReceipts.single, ('c-abdelrahman', 42));
      expect(badge.state.data, 0);
    });

    test('a read on another screen clears the row', () async {
      await vm.load();
      source.markRead('c-abdelrahman', 42);
      await Future<void>.delayed(Duration.zero);
      expect(byId('c-abdelrahman').unread, 0);
      expect(badge.state.data, 0);
    });

    test('pin, mute and mark unread', () async {
      await vm.load();
      await vm.togglePin(byId('c-fatima'));
      expect(byId('c-fatima').pinned, isTrue);
      await vm.toggleMute(byId('c-fatima'));
      expect(byId('c-fatima').muted, isTrue);
      await vm.toggleRead(byId('c-fatima'));
      expect(byId('c-fatima').markedUnread, isTrue);
      await vm.toggleRead(byId('c-fatima'));
      expect(byId('c-fatima').hasUnread, isFalse);
      final stored = (await source.conversations()).firstWhere(
        (c) => c.id == 'c-fatima',
      );
      expect(stored.markedUnread, isFalse);
      expect(stored.pinned && stored.muted, isTrue);
    });

    test('a refused change rolls back', () async {
      await vm.load();
      scenario.value = FixtureState.error;
      await vm.togglePin(byId('c-fatima'));
      expect(byId('c-fatima').pinned, isFalse);
    });

    test('a failed badge load stays hidden and retries later', () async {
      scenario.value = FixtureState.error;
      await badge.ensureLoaded();
      expect(badge.state.data, 0);
      scenario.value = FixtureState.data;
      await badge.ensureLoaded();
      expect(badge.state.data, 2);
    });
  });
}
