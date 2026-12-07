import 'package:flutter_test/flutter_test.dart';
import 'package:usayd_flutter/core/common/clock.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_chat_data_source.dart';
import 'package:usayd_flutter/dev/fixtures/fixture_scenario.dart';
import 'package:usayd_flutter/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:usayd_flutter/features/chat/domain/chat_outbox.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_entities.dart';
import 'package:usayd_flutter/features/chat/domain/entities/chat_thread.dart';
import 'package:usayd_flutter/features/chat/presentation/view_models/thread_view_model.dart';

final _now = DateTime.utc(2026, 12, 1, 15, 55);

/// A clock the test moves by hand.
class _StepClock implements Clock {
  _StepClock(this.at);

  DateTime at;

  @override
  DateTime nowUtc() => at;
}

void main() {
  late _StepClock clock;
  late FixtureScenario scenario;
  late FixtureChatDataSource source;
  late ChatOutbox outbox;
  late ThreadViewModel vm;

  setUp(() {
    clock = _StepClock(_now);
    scenario = FixtureScenario();
    source = FixtureChatDataSource(scenario, clock, role: () => 'learner');
    final repo = ChatRepositoryImpl(source, source);
    outbox = ChatOutbox(repo);
    vm = ThreadViewModel(repository: repo, outbox: outbox, clock: clock);
  });

  tearDown(() async {
    vm.dispose();
    await outbox.close();
  });

  ChatThread state() => vm.thread.state.data!;
  ChatMessage byText(String text) =>
      state().messages.lastWhere((m) => m.text == text);
  ChatMessage byId(String id) =>
      state().messages.singleWhere((m) => m.id == id);

  /// Sends [text] and waits for the server's copy.
  Future<ChatMessage> sent(String text) async {
    vm.send(text);
    await pumpEventQueue();
    return byText(text);
  }

  test('the sample threads carry quotes, reactions and an edit', () async {
    await vm.load('c-abdelrahman');
    final note = byText('ممتاز! انتبه لمدّ «الرحمن» في الآية الثالثة.');
    expect(note.myReaction, ChatReaction.dua);
    final gotIt = byText('Got it — I’ll practise the madd tonight.');
    expect(gotIt.edited, isTrue);
    expect(gotIt.quote?.messageId, note.id);
    expect(
      byText('نعم إن شاء الله، وسنراجع أحكام الإخفاء أيضًا.').quote?.text,
      'أستاذ، هل نبدأ غدًا بسورة القلم؟',
    );
  });

  test('reply: my message carries the quote, then the target clears', () async {
    await vm.load('c-maryam');
    final theirs = byText('ممتاز، وركّز على الوقف في الآية الخامسة');
    vm.startReply(theirs);
    expect(state().replyTo, same(theirs));

    final reply = await sent('حاضر يا أستاذة');
    expect(reply.pending, isFalse);
    expect(reply.quote?.messageId, theirs.id);
    expect(state().replyTo, isNull);

    vm
      ..startReply(theirs)
      ..cancelTarget();
    expect(state().replyTo, isNull);
  });

  test('edit: mine, inside the window; Send saves it', () async {
    await vm.load('c-maryam');
    vm.startEdit(byText('حاضر'));
    expect(state().editing, isNull, reason: 'sent an hour ago');

    final mine = await sent('سأرسل التلاوة');
    vm.startEdit(mine);
    expect(state().editing, same(mine));
    vm.send('سأرسل التلاوة بعد العصر');
    await pumpEventQueue();
    final edited = byId(mine.id);
    expect(edited.text, 'سأرسل التلاوة بعد العصر');
    expect(edited.edited, isTrue);
    expect(state().editing, isNull);
    expect(state().messages.where((m) => m.text.startsWith('سأرسل')), [
      edited,
    ], reason: 'no new message');
    final stored = await source.messages('c-maryam');
    expect(stored.messages.last.text, 'سأرسل التلاوة بعد العصر');

    vm.startEdit(edited);
    expect(await vm.saveEdit(edited.text), isTrue, reason: 'unchanged');
    expect(byId(mine.id).editedAt, edited.editedAt);
  });

  test(
    'edit: refused once the window passes, and when the server refuses',
    () async {
      await vm.load('c-maryam');
      final mine = await sent('سأرسل الواجب');
      vm.startEdit(mine);
      clock.at = _now.add(const Duration(minutes: 15));
      expect(await vm.saveEdit('سأرسل الواجب غدًا'), isFalse);
      expect(byId(mine.id).text, 'سأرسل الواجب');

      clock.at = _now;
      vm.startEdit(byId(mine.id));
      scenario.value = FixtureState.error;
      expect(await vm.saveEdit('سأرسل الواجب الآن'), isFalse);
      expect(byId(mine.id).text, 'سأرسل الواجب', reason: 'rolled back');
      expect(byId(mine.id).edited, isFalse);
    },
  );

  test('react: toggles mine with the counts; a refusal rolls back', () async {
    await vm.load('c-abdelrahman');
    final note = byText('ممتاز! انتبه لمدّ «الرحمن» في الآية الثالثة.');
    expect(await vm.react(note, ChatReaction.dua), isTrue);
    expect(byId(note.id).reactions, isEmpty);
    expect(byId(note.id).myReaction, isNull);

    expect(await vm.react(byId(note.id), ChatReaction.heart), isTrue);
    expect(byId(note.id).reactions, {ChatReaction.heart: 1});

    scenario.value = FixtureState.error;
    expect(await vm.react(byId(note.id), ChatReaction.star), isFalse);
    expect(byId(note.id).myReaction, ChatReaction.heart);
    expect(byId(note.id).reactions, {ChatReaction.heart: 1});
  });

  test('delete: a tombstone for everyone, gone for me', () async {
    await vm.load('c-maryam');
    final mine = await sent('رسالة خاطئة');
    expect(await vm.delete(mine, everyone: true), isTrue);
    expect(byId(mine.id).deleted, isTrue);
    expect(byId(mine.id).text, isEmpty);
    expect(state().conversation.lastMessage?.deleted, isTrue);

    final theirs = byText('أرسل تلاوة الملك ١–١٠ عندما تكون جاهزًا');
    expect(await vm.delete(theirs, everyone: true), isFalse);
    expect(await vm.delete(theirs, everyone: false), isTrue);
    expect(state().messages.where((m) => m.id == theirs.id), isEmpty);
    final stored = await source.messages('c-maryam');
    expect(stored.messages.where((m) => m.id == theirs.id), isEmpty);
  });

  test('delete: a refusal brings the message back', () async {
    await vm.load('c-maryam');
    final theirs = byText('أرسل تلاوة الملك ١–١٠ عندما تكون جاهزًا');
    scenario.value = FixtureState.error;
    expect(await vm.delete(theirs, everyone: false), isFalse);
    expect(byId(theirs.id).text, theirs.text);
  });

  test('delete: a failed message just leaves the outbox', () async {
    await vm.load('c-maryam');
    scenario.value = FixtureState.error;
    vm.send('لن تصل');
    await pumpEventQueue();
    final failed = byText('لن تصل');
    expect(failed.status, DeliveryStatus.failed);

    scenario.value = FixtureState.data;
    expect(await vm.delete(failed, everyone: false), isTrue);
    expect(state().messages.where((m) => m.text == 'لن تصل'), isEmpty);
    expect(outbox.pending('c-maryam'), isEmpty);
  });

  test('report: only theirs, recorded once sent', () async {
    await vm.load('c-maryam');
    final theirs = byText('أرسل تلاوة الملك ١–١٠ عندما تكون جاهزًا');
    expect(await vm.report(theirs), isTrue);
    expect(source.actions.reports, [('c-maryam', theirs.id)]);
    expect(await vm.report(byText('حاضر')), isFalse);
  });

  test('reveal loads older pages until the quoted message shows', () async {
    await vm.load('c-abdelrahman');
    expect(state().messages, hasLength(30));
    expect(await vm.reveal('c-abdelrahman-m2'), isTrue);
    expect(state().messages, hasLength(42));
    expect(await vm.reveal('c-abdelrahman-m99'), isFalse);
  });

  test('a delete from my other device ends a reply to it', () async {
    await vm.load('c-maryam');
    final mine = await sent('سؤال عن الواجب');
    vm.startReply(mine);
    await source.deleteMessage('c-maryam', mine.id, everyone: true);
    await pumpEventQueue();
    expect(byId(mine.id).deleted, isTrue);
    expect(state().replyTo, isNull);
  });
}
