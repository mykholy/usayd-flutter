import '../../core/common/models/failure.dart';
import '../../features/chat/domain/entities/chat_entities.dart';
import '../../features/chat/domain/message_rules.dart';
import 'fixture_scenario.dart';

/// SAMPLE message actions for `FixtureChatDataSource` (USYD-767): edit,
/// delete, react and report, and marking homework (USYD-768), with the
/// rules the server is expected to enforce. Changes go out as `message:updated`, like the proposed socket.
class SampleChatActions {
  SampleChatActions({
    required FixtureScenario scenario,
    required DateTime Function() now,
    required List<ChatMessage> Function(String conversationId) thread,
    required void Function(String conversationId, String messageId) hide,
    required void Function(ChatEvent event) emit,
  }) : _scenario = scenario,
       _now = now,
       _thread = thread,
       _hide = hide,
       _emit = emit;

  final FixtureScenario _scenario;
  final DateTime Function() _now;
  final List<ChatMessage> Function(String conversationId) _thread;
  final void Function(String conversationId, String messageId) _hide;
  final void Function(ChatEvent event) _emit;

  /// Reported messages, newest last (tests).
  final reports = <(String, String)>[];

  /// Uploaded files, newest last (tests).
  final uploads = <AttachmentBody>[];

  ChatMessage _find(String conversationId, String messageId) =>
      _thread(conversationId).firstWhere(
        (m) => m.id == messageId,
        orElse: () => throw const Failure('MESSAGE_NOT_FOUND', code: 404),
      );

  ChatMessage _publish(ChatMessage m) {
    _emit(MessageUpdated(m));
    return m;
  }

  Future<ChatMessage> edit(String c, String id, String text) =>
      _scenario.run(() {
        final m = _find(c, id);
        if (!MessageRules.canEdit(m, _now())) throw _closed;
        return _publish(MessageRules.edit(m, text, _now()));
      }, errorCode: 'MESSAGE_NOT_EDITED');

  Future<void> delete(String c, String id, {required bool everyone}) =>
      _scenario.run(() {
        final m = _find(c, id);
        if (!everyone) return _hide(c, id);
        if (!MessageRules.canDeleteForEveryone(m, _now())) throw _closed;
        _publish(MessageRules.tombstone(m));
      }, errorCode: 'MESSAGE_NOT_DELETED');

  Future<ChatMessage> react(String c, String id, ChatReaction? reaction) =>
      _scenario.run(() {
        final m = _find(c, id);
        if (!MessageRules.canReact(m)) throw _closed;
        return _publish(MessageRules.react(m, reaction));
      }, errorCode: 'REACTION_NOT_SAVED');

  Future<void> report(String c, String id) => _scenario.run(() {
    if (!MessageRules.canReport(_find(c, id))) throw _closed;
    reports.add((c, id));
  }, errorCode: 'REPORT_NOT_SENT');

  Future<ChatMessage> homework(String c, String id, {required bool done}) =>
      _scenario.run(() {
        final m = _find(c, id);
        if (!MessageRules.canMarkHomework(m)) throw _closed;
        return _publish(MessageRules.markHomework(m, done: done));
      }, errorCode: 'HOMEWORK_NOT_SAVED');

  /// Takes my file as uploaded, without its bytes (USYD-768).
  Future<String> upload(String c, MessageKind kind, AttachmentBody file) =>
      _scenario.run(() {
        uploads.add(file);
        return 'upload-${uploads.length}';
      }, errorCode: 'UPLOAD_FAILED');

  static const _closed = Failure('MESSAGE_ACTION_NOT_ALLOWED', code: 409);
}
