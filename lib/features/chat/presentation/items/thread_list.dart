part of '../chat_thread_screen.dart';

/// The conversation, newest at the bottom: runs of bubbles, day lines,
/// “New messages”, notices and the typing dots. Scrolling up loads older
/// pages without moving what is on screen. Away from the bottom, a button
/// goes back to the latest message and counts what arrived meanwhile.
class _ThreadList extends StatefulWidget {
  const _ThreadList({
    required this.thread,
    required this.viewModel,
    required this.say,
  });

  final ChatThread thread;
  final ThreadViewModel viewModel;
  final _Say say;

  @override
  State<_ThreadList> createState() => _ThreadListState();
}

class _ThreadListState extends State<_ThreadList> {
  /// Further than this from the bottom, the latest button shows.
  static const _awayAfter = 320.0;

  /// Closer than this to the top, the older page loads.
  static const _olderWithin = 480.0;

  final _scroll = ScrollController();
  bool _away = false;
  int _unseen = 0;

  /// Messages that arrived since the thread opened and have not risen in
  /// yet (by `clientId ?? id`).
  final _fresh = <String>{};

  late final _BubbleActions _actions = (
    retry: widget.viewModel.retry,
    options: _options,
    reply: widget.viewModel.startReply,
    react: _react,
    quote: null,
  );

  void _options(ChatMessage m) => unawaited(
    _showMessageOptions(
      context,
      viewModel: widget.viewModel,
      message: m,
      peer: widget.thread.conversation.peer.name,
      say: widget.say,
    ),
  );

  /// A tap on a reaction under a bubble toggles mine.
  Future<void> _react(ChatMessage m, ChatReaction reaction) async {
    unawaited(HapticFeedback.selectionClick());
    final done = await widget.viewModel.react(m, reaction);
    if (!done && mounted) {
      widget.say(UsaydIcons.circleAlert, context.l10n.chatActionFailed);
    }
  }

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadOlderIfShort();
  }

  @override
  void didUpdateWidget(_ThreadList oldWidget) {
    super.didUpdateWidget(oldWidget);
    _markArrivals(oldWidget.thread.messages);
    final before = oldWidget.thread.messages.lastOrNull;
    final last = widget.thread.messages.lastOrNull;
    // A new last message (not mine turning from pending to confirmed).
    if (last != null &&
        last.id != before?.id &&
        (last.clientId == null || last.clientId != before?.clientId)) {
      if (last.mine) {
        unawaited(_toLatest());
      } else if (_away) {
        _unseen++;
      }
    }
    // Only after a page arrives: a failed page must not retry in a loop.
    if (widget.thread.messages.length != oldWidget.thread.messages.length) {
      _loadOlderIfShort();
    }
  }

  /// New messages after the previous last one (not an older page).
  void _markArrivals(List<ChatMessage> before) {
    final known = {for (final m in before) _keyOf(m)};
    for (final m in widget.thread.messages.reversed) {
      final key = _keyOf(m);
      if (known.contains(key)) break;
      _fresh.add(key);
    }
  }

  static String _keyOf(ChatMessage m) => m.clientId ?? m.id;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    final away = _scroll.offset > _awayAfter;
    if (away != _away) {
      setState(() {
        _away = away;
        if (!away) _unseen = 0;
      });
    }
    if (_scroll.position.extentAfter < _olderWithin) {
      unawaited(widget.viewModel.loadOlder());
    }
  }

  /// A first page shorter than the screen cannot be scrolled: load more.
  void _loadOlderIfShort() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (mounted &&
        _scroll.hasClients &&
        _scroll.position.extentAfter < _olderWithin) {
      unawaited(widget.viewModel.loadOlder());
    }
  });

  Future<void> _toLatest() async {
    if (!_scroll.hasClients) return;
    final motion = context.motion;
    if (motion.enabled) {
      await _scroll.animateTo(
        0,
        duration: motion.slideExit,
        curve: UsaydMotion.standardCurve,
      );
    } else {
      _scroll.jumpTo(0);
    }
    // Messages that arrived while away are measured on the way down, and
    // the list corrects its offset by their height: go the rest of the way.
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && _scroll.hasClients && _scroll.offset != 0) {
          _scroll.jumpTo(0);
        }
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final fmt = context.fmt;
    final zone = context.watch<AppPreferencesCubit>().state.data.timezone;
    final t = widget.thread;
    final peer = t.conversation.peer.name;
    final now = widget.viewModel.now();
    final items = ThreadRules.items(
      t.messages,
      sameDay: (a, b) => fmt.isSameLocalDay(a, b, zone),
      unread: t.unreadAtOpen,
      typing: t.conversation.typing,
    );
    return LayoutBuilder(
      builder: (context, box) => Stack(
        children: [
          ListView.builder(
            controller: _scroll,
            reverse: true,
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.fromLTRB(
              UsaydSpace.gutter,
              UsaydSpace.s4,
              UsaydSpace.gutter,
              UsaydSpace.s16,
            ),
            itemCount: items.length + (t.loadingOlder ? 1 : 0),
            itemBuilder: (context, i) => i == items.length
                ? const _OlderSpinner()
                : switch (items[i]) {
                    ThreadBubble b => _Arrival(
                      key: ValueKey(_keyOf(b.message)),
                      animate: _fresh.contains(_keyOf(b.message)),
                      mine: b.message.mine,
                      onEnd: () => _fresh.remove(_keyOf(b.message)),
                      child: _Bubble(
                        item: b,
                        peer: peer,
                        zone: zone,
                        maxWidth: box.maxWidth * 0.78,
                        actions: _actions,
                      ),
                    ),
                    ThreadDay(:final at) => _DayLine(
                      at: at,
                      now: now,
                      zone: zone,
                    ),
                    ThreadNewMessages(:final count) => _NewLine(count: count),
                    ThreadNotice(:final message) => _NoticePill(
                      message: message,
                      zone: zone,
                    ),
                    ThreadTyping() => _Arrival(
                      key: const ValueKey('typing'),
                      animate: true,
                      mine: false,
                      child: _TypingBubble(name: peer),
                    ),
                  },
          ),
          PositionedDirectional(
            end: UsaydSpace.gutter,
            bottom: UsaydSpace.s16,
            child: _LatestButton(
              visible: _away,
              unseen: _unseen,
              onTap: () => unawaited(_toLatest()),
            ),
          ),
        ],
      ),
    );
  }
}
