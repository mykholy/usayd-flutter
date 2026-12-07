import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/chat/data/datasources/chat_remote_data_source.dart';
import 'package:usayd_flutter/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:usayd_flutter/features/chat/domain/chat_outbox.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';
import 'package:usayd_flutter/features/chat/domain/message_rules.dart';
import 'package:usayd_flutter/features/chat/presentation/view_models/thread_view_model.dart';

final _now = DateTime.utc(2026, 12, 1, 15, 55);
const _task = 'احفظي الفاتحة مع مراجعة المدود';

ChatMessage _homework({
  bool mine = false,
  DateTime? due,
  bool done = false,
  MessageKind kind = MessageKind.homework,
  bool deleted = false,
  DeliveryStatus status = DeliveryStatus.read,
  MessageBody? body,
}) => ChatMessage(
  id: 'h',
  conversationId: 'c',
  mine: mine,
  kind: kind,
  sentAt: _now.subtract(const Duration(days: 1)),
  seq: status == DeliveryStatus.sending ? -1 : 4,
  text: 'القلم ١–١٦',
  status: status,
  deleted: deleted,
  body: body ?? HomeworkBody(due: due, done: done),
);

void main() {
  test('only the learner who got live homework marks it (USYD-768)', () {
    expect(MessageRules.canMarkHomework(_homework()), isTrue);
    expect(MessageRules.canMarkHomework(_homework(mine: true)), isFalse);
    expect(MessageRules.canMarkHomework(_homework(deleted: true)), isFalse);
    expect(
      MessageRules.canMarkHomework(_homework(status: DeliveryStatus.sending)),
      isFalse,
    );
    expect(
      MessageRules.canMarkHomework(_homework(kind: MessageKind.text)),
      isFalse,
    );
    expect(
      MessageRules.canMarkHomework(
        _homework(body: const QuranBody(surah: 1, fromAyah: 1, toAyah: 7)),
      ),
      isFalse,
      reason: 'a body that does not match its kind is ignored',
    );
  });

  test('marking keeps the due time; anything else stays as it is', () {
    final due = _now.add(const Duration(days: 2));
    final marked = MessageRules.markHomework(_homework(due: due), done: true);
    expect(marked.body, isA<HomeworkBody>());
    final body = marked.body! as HomeworkBody;
    expect(body.done, isTrue);
    expect(body.due, due);
    final quran = _homework(
      body: const QuranBody(surah: 1, fromAyah: 1, toAyah: 7),
    );
    expect(MessageRules.markHomework(quran, done: true), same(quran));
  });

  test('homework is open, overdue after its due time, or done', () {
    HomeworkStatus status(DateTime? due, {bool done = false}) =>
        MessageRules.homeworkStatus(HomeworkBody(due: due, done: done), _now);
    expect(status(null), HomeworkStatus.open);
    expect(status(_now.add(const Duration(minutes: 1))), HomeworkStatus.open);
    expect(status(_now), HomeworkStatus.open, reason: 'due at this minute');
    expect(
      status(_now.subtract(const Duration(minutes: 1))),
      HomeworkStatus.overdue,
    );
    expect(
      status(_now.subtract(const Duration(days: 3)), done: true),
      HomeworkStatus.done,
      reason: 'done late is still done',
    );
  });

  test('production has no homework endpoint yet: not integrated', () {
    expect(
      const ChatRepositoryImpl(
        PendingChatRemoteDataSource(),
        UnavailableChatRealtime(),
      ).markHomework('c', 'm', done: true),
      throwsA(
        isA<Failure>().having((f) => f.kind, 'kind', FailureKind.notIntegrated),
      ),
    );
  });

  group('the thread', () {
    late FixtureScenario scenario;
    late FixtureChatDataSource source;
    late ChatOutbox outbox;
    late ThreadViewModel vm;

    setUp(() {
      scenario = FixtureScenario();
      source = FixtureChatDataSource(
        scenario,
        FixedClock(_now),
        role: () => 'learner',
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

    ChatMessage task() =>
        vm.thread.state.data!.messages.singleWhere((m) => m.text == _task);
    bool done() => (task().body! as HomeworkBody).done;

    test('marks done and back, and the sample server keeps it', () async {
      await vm.load('c-fatima');
      expect(done(), isFalse);
      expect(await vm.markHomework(task(), done: true), isTrue);
      expect(done(), isTrue);
      final stored = await source.messages('c-fatima');
      expect(
        stored.messages.singleWhere((m) => m.text == _task).body,
        isA<HomeworkBody>().having((h) => h.done, 'done', isTrue),
      );
      expect(await vm.markHomework(task(), done: false), isTrue);
      expect(done(), isFalse);
    });

    test('a refusal takes the tick back; my own messages refuse', () async {
      await vm.load('c-fatima');
      scenario.value = FixtureState.error;
      expect(await vm.markHomework(task(), done: true), isFalse);
      expect(done(), isFalse);

      scenario.value = FixtureState.data;
      final mine = vm.thread.state.data!.messages.lastWhere((m) => m.mine);
      expect(await vm.markHomework(mine, done: true), isFalse);
      expect(
        source.actions.homework('c-fatima', mine.id, done: true),
        throwsA(isA<Failure>().having((f) => f.code, 'code', 409)),
      );
    });
  });
}
