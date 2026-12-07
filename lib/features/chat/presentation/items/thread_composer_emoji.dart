part of '../chat_thread_screen.dart';

/// The composer's emoji panel (USYD-768). The emoji key swaps the keyboard
/// for the panel and back; a tap in the field or Back closes it. An emoji
/// goes in where the cursor is, and Delete takes away one character (a
/// whole emoji, even one made of several code points).
mixin _ComposerEmoji on State<_Composer> {
  TextEditingController get _text;
  FocusNode get _focus;

  bool _emoji = false;

  void _toggleEmoji() {
    unawaited(HapticFeedback.selectionClick());
    if (_emoji) {
      setState(() => _emoji = false);
      _focus.requestFocus();
    } else {
      _focus.unfocus();
      setState(() => _emoji = true);
    }
  }

  /// A tap in the field: the keyboard comes back instead of the panel.
  void _closeEmoji() {
    if (_emoji) setState(() => _emoji = false);
  }

  TextSelection get _cursor {
    final selection = _text.selection;
    return selection.isValid
        ? selection
        : TextSelection.collapsed(offset: _text.text.length);
  }

  void _type(String text, int cursor) {
    _text.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: cursor),
    );
    widget.viewModel.composing(text);
  }

  void _insertEmoji(String emoji) {
    unawaited(HapticFeedback.selectionClick());
    final at = _cursor;
    _type(
      _text.text.replaceRange(at.start, at.end, emoji),
      at.start + emoji.length,
    );
  }

  void _deleteBack() {
    final at = _cursor;
    final text = _text.text;
    if (!at.isCollapsed) {
      return _type(text.replaceRange(at.start, at.end, ''), at.start);
    }
    if (at.start == 0) return;
    final before = text.substring(0, at.start).characters.skipLast(1);
    _type('$before${text.substring(at.start)}', before.string.length);
  }
}
