import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';

import 'toast_message.dart';

/// Shows toasts one at a time (USYD-758).
///
/// Widgets use `context.toast`; code without a context (cubits, the chat)
/// uses the app's controller from DI. A toast stays [defaultDuration], or
/// [actionDuration] when it has an action. With a screen reader on, a toast
/// with an action stays until it is dismissed, so there is time to reach
/// the action. The same message is never queued twice.
///
/// The host animates: [visible] turns false when a toast should leave, and
/// the host calls [exited] once it is gone, which brings the next one.
class ToastController extends ChangeNotifier {
  ToastController({
    this.defaultDuration = const Duration(seconds: 4),
    this.actionDuration = const Duration(seconds: 6),
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  final Duration defaultDuration;
  final Duration actionDuration;

  /// Wall clock for the pause arithmetic (injected in tests).
  final DateTime Function() _now;

  final Queue<ToastMessage> _queue = Queue();
  ToastMessage? _current;
  bool _visible = false;
  bool _paused = false;
  bool _screenReader = false;
  Timer? _timer;
  Duration _remaining = Duration.zero;
  DateTime? _startedAt;

  /// The toast on screen, or leaving it.
  ToastMessage? get current => _current;

  /// False while [current] leaves.
  bool get visible => _visible;

  bool get paused => _paused;

  /// How long [current] stays, or null when it stays until dismissed.
  Duration? get lifetime {
    final m = _current;
    return m == null ? null : _lifetimeOf(m);
  }

  /// Set by the host from the platform's accessible navigation setting.
  set screenReader(bool value) => _screenReader = value;

  void show(ToastMessage message) {
    final shown = _current;
    if ((shown != null && _visible && shown.sameAs(message)) ||
        _queue.any(message.sameAs)) {
      return;
    }
    _queue.add(message);
    if (shown == null) _advance();
  }

  void success(String title, {String? message}) => show(
    ToastMessage(tone: ToastTone.success, title: title, message: message),
  );

  void info(String title, {String? message}) =>
      show(ToastMessage(tone: ToastTone.info, title: title, message: message));

  void warning(String title, {String? message}) => show(
    ToastMessage(tone: ToastTone.warning, title: title, message: message),
  );

  void error(String title, {String? message}) =>
      show(ToastMessage(tone: ToastTone.error, title: title, message: message));

  /// Starts the current toast's exit (close, swipe, action or time out).
  void dismiss() {
    if (_current == null || !_visible) return;
    _stopTimer();
    _visible = false;
    notifyListeners();
  }

  /// Called by the host when the leaving toast is gone.
  void exited() {
    if (_visible || _current == null) return;
    _current = null;
    _paused = false;
    _advance();
  }

  /// Drops the current toast and the queue at once, without the exit
  /// animation (the host does this when it goes away).
  void clear() {
    _stopTimer();
    if (_current == null && _queue.isEmpty) return;
    _queue.clear();
    _current = null;
    _visible = false;
    _paused = false;
    notifyListeners();
  }

  /// Holds the countdown while the toast is pressed or dragged.
  void pause() {
    if (_current == null || !_visible || _paused) return;
    _paused = true;
    final started = _startedAt;
    if (_timer != null && started != null) {
      _remaining -= _now().difference(started);
      if (_remaining < Duration.zero) _remaining = Duration.zero;
      _stopTimer();
    }
    notifyListeners();
  }

  void resume() {
    if (!_paused) return;
    _paused = false;
    if (_current != null && _visible && lifetime != null) _startTimer();
    notifyListeners();
  }

  /// Runs the action and dismisses the toast.
  void runAction() {
    final action = _current?.onAction;
    if (action == null || !_visible) return;
    action();
    dismiss();
  }

  Duration? _lifetimeOf(ToastMessage m) {
    if (m.hasAction && _screenReader) return null;
    return m.duration ?? (m.hasAction ? actionDuration : defaultDuration);
  }

  void _advance() {
    if (_queue.isEmpty) {
      notifyListeners();
      return;
    }
    final next = _queue.removeFirst();
    _current = next;
    _visible = true;
    final life = _lifetimeOf(next);
    if (life != null) {
      _remaining = life;
      _startTimer();
    }
    notifyListeners();
  }

  void _startTimer() {
    _startedAt = _now();
    _timer = Timer(_remaining, dismiss);
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _startedAt = null;
  }

  @override
  void dispose() {
    _stopTimer();
    super.dispose();
  }
}
