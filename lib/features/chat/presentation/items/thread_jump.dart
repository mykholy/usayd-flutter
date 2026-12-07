part of '../chat_thread_screen.dart';

/// The bubble's key in the list: its `clientId` while it is mine and on its
/// way, so it keeps its place when the server confirms it.
String _bubbleKey(ChatMessage m) => m.clientId ?? m.id;

/// Moving through the thread: back down to the latest message, or up to the
/// message a quote points at (USYD-767). Older pages load until it is in the
/// thread, the list climbs a screen at a time until it is built, centres it,
/// and it glows briefly in lamp gold. Screen readers hear what it says.
mixin _ThreadJump on State<_ThreadList> {
  /// How long the message found stays lit.
  static const _flashFor = Duration(milliseconds: 1400);

  /// The most screens to climb while looking for it.
  static const _climbMax = 40;

  final _scroll = ScrollController();
  final _anchors = <String, GlobalKey>{};
  String? _flashed;
  Timer? _flashTimer;

  /// One key per bubble, to find it once it is built.
  GlobalKey _anchor(String key) => _anchors.putIfAbsent(key, GlobalKey.new);

  @override
  void dispose() {
    _flashTimer?.cancel();
    _scroll.dispose();
    super.dispose();
  }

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

  /// A tap on a quote (or the screen reader's “Show the original message”).
  Future<void> _jumpTo(MessageQuote quote) async {
    unawaited(HapticFeedback.selectionClick());
    final there = await widget.viewModel.reveal(quote.messageId);
    if (!mounted) return;
    if (!there) return _missing();
    // The page that brought it is laid out in the next frame.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) return;
    final target = widget.thread.messages
        .where((m) => m.id == quote.messageId)
        .firstOrNull;
    if (target == null) return _missing();
    final key = _bubbleKey(target);
    for (var i = 0; i < _climbMax && !_built(key); i++) {
      final p = _scroll.position;
      if (p.pixels >= p.maxScrollExtent) break;
      final up = p.pixels + p.viewportDimension * 0.8;
      _scroll.jumpTo(up.clamp(0.0, p.maxScrollExtent));
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    final found = _anchors[key]?.currentContext;
    if (found == null || !found.mounted) return _missing();
    final motion = context.motion;
    await Scrollable.ensureVisible(
      found,
      alignment: 0.5,
      duration: motion.slideExit,
      curve: UsaydMotion.standardCurve,
    );
    if (!mounted) return;
    _flashTimer?.cancel();
    setState(() => _flashed = key);
    _flashTimer = Timer(_flashFor, () {
      if (mounted) setState(() => _flashed = null);
    });
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        chatSpoken(context, [
          if (target.mine)
            context.l10n.chatYou
          else
            widget.thread.conversation.peer.name,
          chatMessageSummary(context, target),
        ]),
        Directionality.of(context),
      ),
    );
  }

  bool _built(String key) => _anchors[key]?.currentContext != null;

  void _missing() =>
      widget.say(UsaydIcons.circleAlert, context.l10n.chatQuoteMissing);
}

/// A soft lamp-gold band behind the message the thread just jumped to; it
/// fades in and out (and simply shows under reduced motion).
class _Flash extends StatelessWidget {
  const _Flash({super.key, required this.on, required this.child});

  final bool on;
  final Widget child;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: context.motion.slow,
    curve: UsaydMotion.standardCurve,
    decoration: BoxDecoration(
      color: context.tokens.lamp.withValues(alpha: on ? 0.2 : 0),
      borderRadius: BorderRadius.circular(UsaydRadius.md),
    ),
    child: child,
  );
}
