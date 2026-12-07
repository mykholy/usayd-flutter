import 'package:flutter/foundation.dart';

/// The four toast tones (USYD-758).
enum ToastTone { success, info, warning, error }

/// One toast: a [title], an optional second line [message], and an
/// optional action ([actionLabel] + [onAction], e.g. “Undo” or “Retry”).
@immutable
class ToastMessage {
  const ToastMessage({
    required this.tone,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.duration,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'An action needs both a label and a callback.',
       );

  final ToastTone tone;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Overrides the default time on screen (4 s, or 6 s with an action).
  final Duration? duration;

  bool get hasAction => onAction != null;

  /// The same tone and text: shown once, never stacked twice.
  bool sameAs(ToastMessage other) =>
      tone == other.tone && title == other.title && message == other.message;
}
