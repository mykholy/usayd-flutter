import 'dart:async';

import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit.dart';
import 'package:usayd_flutter/core/blocs/generic_cubit/generic_cubit_load.dart';
import 'package:usayd_flutter/core/common/models/failure.dart';

import '../../domain/entities/chat_entities.dart';
import '../../domain/inbox_rules.dart';
import '../../domain/repositories/chat_repository.dart';

/// App-wide unread count behind the messages button (muted excluded).
/// Loaded once; the inbox keeps it current while open.
class ChatUnreadBadge extends GenericCubit<int> {
  ChatUnreadBadge(this._repository) : super(0);

  final ChatRepository _repository;
  bool _requested = false;

  /// First read for the badge. A failure leaves the badge hidden.
  Future<void> ensureLoaded() async {
    if (_requested) return;
    _requested = true;
    try {
      update(await _repository.conversations());
    } on Failure {
      _requested = false;
    }
  }

  void update(Iterable<Conversation> all) =>
      onUpdateData(InboxRules.unreadTotal(all));
}

/// UX-CHAT-001 · inbox (USYD-765). Loads the conversations, then listens to
/// the realtime events until disposed. Pin, mute and read changes show at
/// once and roll back if the server refuses them.
class InboxViewModel {
  InboxViewModel({
    required ChatRepository repository,
    required ChatUnreadBadge badge,
  }) : _repository = repository,
       _badge = badge;

  final ChatRepository _repository;
  final ChatUnreadBadge _badge;
  StreamSubscription<ChatEvent>? _live;
  bool _isDisposed = false;

  final GenericCubit<List<Conversation>?> conversations = GenericCubit(null);
  final GenericCubit<InboxFilter> filter = GenericCubit(InboxFilter.all);
  final GenericCubit<String> query = GenericCubit('');

  Future<void> load() async {
    final loaded = await conversations.load(_repository.conversations);
    if (!loaded || _isDisposed) return;
    _badge.update(conversations.state.data!);
    _live ??= _repository.events.listen(_onEvent);
  }

  /// The rows to show for the current filter and search.
  List<Conversation> visible(List<Conversation> all) => InboxRules.arrange(
    all,
    filter: filter.state.data,
    query: query.state.data,
  );

  void selectFilter(InboxFilter value) => filter.onUpdateData(value);

  void search(String value) => query.onUpdateData(value);

  /// Opening a conversation clears its badge here at once; the thread
  /// sends the read receipt, so it can still show where the new messages
  /// start.
  void open(Conversation c) {
    if (!c.hasUnread) return;
    unawaited(
      _change(
        c.copyWith(unread: 0, markedUnread: false),
        c.markedUnread
            ? () => _repository.updateConversation(c.id, markedUnread: false)
            : null,
      ),
    );
  }

  Future<void> togglePin(Conversation c) => _change(
    c.copyWith(pinned: !c.pinned),
    () => _repository.updateConversation(c.id, pinned: !c.pinned),
  );

  Future<void> toggleMute(Conversation c) => _change(
    c.copyWith(muted: !c.muted),
    () => _repository.updateConversation(c.id, muted: !c.muted),
  );

  /// Unread → read (receipt up to the last message); read → marked unread.
  Future<void> toggleRead(Conversation c) {
    if (!c.hasUnread) {
      return _change(
        c.copyWith(markedUnread: true),
        () => _repository.updateConversation(c.id, markedUnread: true),
      );
    }
    final seq = c.lastMessage?.seq;
    if (seq != null && c.unread > 0) _repository.markRead(c.id, seq);
    return _change(
      c.copyWith(unread: 0, markedUnread: false),
      c.markedUnread
          ? () => _repository.updateConversation(c.id, markedUnread: false)
          : null,
    );
  }

  Future<void> _change(Conversation next, Future<void> Function()? save) async {
    final before = _find(next.id);
    if (before == null) return;
    _replace(next);
    if (save == null) return;
    try {
      await save();
    } on Failure {
      _replace(before);
    }
  }

  Conversation? _find(String id) {
    for (final c in conversations.state.data ?? const <Conversation>[]) {
      if (c.id == id) return c;
    }
    return null;
  }

  void _replace(Conversation next) => _set([
    for (final c in conversations.state.data ?? const <Conversation>[])
      c.id == next.id ? next : c,
  ]);

  void _onEvent(ChatEvent event) {
    final all = conversations.state.data;
    if (all != null) _set(InboxRules.apply(all, event));
  }

  void _set(List<Conversation> all) {
    if (_isDisposed) return;
    conversations.onUpdateData(all);
    _badge.update(all);
  }

  void dispose() {
    if (_isDisposed) return;
    _isDisposed = true;
    unawaited(_live?.cancel());
    conversations.close();
    filter.close();
    query.close();
  }
}
