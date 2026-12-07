part of 'thread_view_model.dart';

/// The actions on one message (USYD-767): reply, edit, react, delete and
/// report, and marking homework done (USYD-768). Each shows at once and is
/// rolled back if the server refuses; the result says whether it went
/// through, for the toast.
extension ThreadActions on ThreadViewModel {
  /// How many older pages [reveal] loads at most to find a message.
  static const revealPages = 10;

  /// My next message replies to [m]: its quote shows above the composer.
  void startReply(ChatMessage m) {
    if (MessageRules.canReply(m)) _update((t) => t.withTarget(replyTo: m));
  }

  /// The composer edits [m]; Send saves the new text.
  void startEdit(ChatMessage m) {
    if (MessageRules.canEdit(m, now())) {
      _update((t) => t.withTarget(editing: m));
    }
  }

  /// Drops the reply or the edit in the composer.
  void cancelTarget() => _update((t) => t.withTarget());

  /// Saves the edit in the composer with [text]. Unchanged text just ends
  /// the edit; once [MessageRules.editWindow] has passed it is refused.
  Future<bool> saveEdit(String text) async {
    final m = thread.state.data?.editing;
    final body = text.trim();
    if (m == null || body.isEmpty) return false;
    cancelTarget();
    if (body == m.text) return true;
    if (!MessageRules.canEdit(m, now())) return false;
    _put(MessageRules.edit(m, body, now()));
    try {
      _put(await _repository.editMessage(m.conversationId, m.id, body));
      return true;
    } on Failure {
      _put(m);
      return false;
    }
  }

  /// Chooses [reaction] on [m]; the same one again takes it back.
  Future<bool> react(ChatMessage m, ChatReaction reaction) async {
    if (!MessageRules.canReact(m)) return false;
    final mine = MessageRules.nextReaction(m, reaction);
    _put(MessageRules.react(m, mine));
    try {
      _put(await _repository.react(m.conversationId, m.id, mine));
      return true;
    } on Failure {
      _put(m);
      return false;
    }
  }

  /// The learner marks the homework in [m] done, or not done again
  /// (USYD-768). It shows at once and goes back if the server refuses.
  Future<bool> markHomework(ChatMessage m, {required bool done}) async {
    if (!MessageRules.canMarkHomework(m)) return false;
    _put(MessageRules.markHomework(m, done: done));
    try {
      _put(await _repository.markHomework(m.conversationId, m.id, done: done));
      return true;
    } on Failure {
      _put(m);
      return false;
    }
  }

  /// Sends the photo, video or file I [picked] (USYD-768), as a reply while
  /// replying. It shows at once with a clock, uploads, then goes out like
  /// text; offline it waits in the outbox.
  void sendMedia(PickedMedia picked) =>
      _sendFile(picked.kind, picked.file, picked.length);

  /// Sends the voice note I [recorded] (USYD-768), like [sendMedia].
  void sendVoice(RecordedVoice recorded) => _sendFile(
    MessageKind.voice,
    AudioBody(waveform: recorded.waveform, file: recorded.file),
    recorded.length,
  );

  void _sendFile(MessageKind kind, MessageBody body, Duration? length) {
    final t = thread.state.data;
    if (t == null || t.editing != null) return;
    final reply = t.replyTo;
    final draft = _outbox.draft(
      t.conversation.id,
      '',
      now(),
      quote: reply == null ? null : MessageQuote.of(reply),
      kind: kind,
      body: body,
      duration: length,
    );
    _update((t) => t.withTarget().copyWith(messages: _merge(t, draft)));
    _outbox.enqueue(draft);
  }

  /// Deletes [m] for everyone (a “deleted” line stays) or only from my
  /// view. A failed message of mine just leaves the outbox.
  Future<bool> delete(ChatMessage m, {required bool everyone}) async {
    final allowed = everyone
        ? MessageRules.canDeleteForEveryone(m, now())
        : MessageRules.canDeleteForMe(m);
    if (!allowed) return false;
    _dropTargetOn(m.id);
    if (m.pending) {
      final gone = _outbox.discard(m.clientId ?? m.id);
      if (gone) _remove(m.id);
      return gone;
    }
    everyone ? _put(MessageRules.tombstone(m)) : _remove(m.id);
    try {
      await _repository.deleteMessage(
        m.conversationId,
        m.id,
        everyone: everyone,
      );
      return true;
    } on Failure {
      _put(m);
      return false;
    }
  }

  /// Reports the other side's message [m] for review.
  Future<bool> report(ChatMessage m) async {
    if (!MessageRules.canReport(m)) return false;
    try {
      await _repository.reportMessage(m.conversationId, m.id);
      return true;
    } on Failure {
      return false;
    }
  }

  /// Loads older pages until [messageId] is in the thread (a tap on a
  /// quote). False when it is not there: deleted for me, or too far back.
  Future<bool> reveal(String messageId) async {
    bool found() =>
        thread.state.data?.messages.any((m) => m.id == messageId) ?? false;
    for (var i = 0; i < revealPages && !found(); i++) {
      if (!(thread.state.data?.hasMore ?? false)) break;
      await loadOlder();
    }
    return found();
  }

  /// Puts the server's version of [m] in the thread (and in the header's
  /// last message); a reply or an edit of a message deleted meanwhile ends.
  ChatThread _applyUpdate(ChatThread t, ChatMessage m) {
    final c = t.conversation;
    final next = t.copyWith(
      messages: _merge(t, m),
      conversation: c.lastMessage?.id == m.id
          ? c.copyWith(lastMessage: m)
          : null,
    );
    final target = t.replyTo ?? t.editing;
    return m.deleted && target?.id == m.id ? next.withTarget() : next;
  }

  void _put(ChatMessage m) => _update((t) => _applyUpdate(t, m));

  void _remove(String messageId) => _update(
    (t) =>
        t.copyWith(messages: [...t.messages.where((m) => m.id != messageId)]),
  );

  void _dropTargetOn(String messageId) {
    final t = thread.state.data;
    if ((t?.replyTo ?? t?.editing)?.id == messageId) cancelTarget();
  }
}
