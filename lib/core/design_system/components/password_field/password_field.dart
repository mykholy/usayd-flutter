import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../field_label/field_label.dart';
import '../field_message/field_message.dart';
import '../field_shell/field_leading_icon.dart';
import '../field_shell/field_shell.dart';

part 'items/password_reveal_toggle.dart';
part 'items/caps_lock_notice.dart';
part 'items/password_requirements.dart';
part 'items/password_rule_row.dart';

/// One live requirement shown under a new-password field.
class PasswordRule {
  const PasswordRule({required this.label, required this.test});

  final String label;
  final bool Function(String value) test;
}

/// Password / PIN input on the Usayd [FieldShell]:
/// * lock tile + full-height reveal segment (animated eye, “Show” / “Hide”
///   accessible name, toggled state);
/// * no autocorrect / suggestions; left-to-right content that starts at the
///   app's start edge (the right in Arabic);
/// * Caps Lock notice while focused on a hardware keyboard;
/// * optional live [rules] with a strength meter (sign-up).
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.icon = UsaydIcons.lockKeyhole,
    this.required = false,
    this.errorText,
    this.helperText,
    this.rules = const [],
    this.keyboardType,
    this.textInputAction,
    this.autofillHints = const [AutofillHints.password],
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;

  /// Leading tile glyph; null hides the tile (e.g. a PIN in a dialog).
  final IconData? icon;
  final bool required;
  final String? errorText;
  final String? helperText;
  final List<PasswordRule> rules;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  FocusNode? _ownFocus;
  TextEditingController? _ownController;
  bool _revealed = false;
  bool _capsLock = false;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());
  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_refresh);
    _controller.addListener(_onText);
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  void _refresh() {
    _capsLock = HardwareKeyboard.instance.lockModesEnabled.contains(
      KeyboardLockMode.capsLock,
    );
    setState(() {});
  }

  void _onText() {
    if (widget.rules.isNotEmpty) setState(() {});
  }

  bool _onKey(KeyEvent event) {
    if (_focus.hasFocus) _refresh();
    return false;
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _focus.removeListener(_refresh);
    _controller.removeListener(_onText);
    _ownFocus?.dispose();
    _ownController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final c = context.tokens;
    final t = context.type;
    final focused = _focus.hasFocus;
    final error = w.errorText;
    final glyph = w.icon;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s6,
      children: [
        FieldLabel(text: w.label, required: w.required),
        FieldShell(
          focused: focused,
          hasError: error != null,
          enabled: w.enabled,
          leading: glyph == null
              ? null
              : FieldLeadingIcon(
                  icon: glyph,
                  focused: focused,
                  hasError: error != null,
                ),
          trailing: _PasswordRevealToggle(
            revealed: _revealed,
            enabled: w.enabled,
            onPressed: () => setState(() => _revealed = !_revealed),
          ),
          child: Semantics(
            label: w.label,
            hint: error ?? w.helperText,
            textField: true,
            obscured: !_revealed,
            child: TextField(
              controller: _controller,
              focusNode: _focus,
              enabled: w.enabled,
              obscureText: !_revealed,
              obscuringCharacter: '•',
              autocorrect: false,
              enableSuggestions: false,
              keyboardType: w.keyboardType ?? TextInputType.visiblePassword,
              textInputAction: w.textInputAction,
              autofillHints: w.autofillHints,
              onChanged: w.onChanged,
              onSubmitted: w.onSubmitted,
              // Left-to-right content, aligned to the app's start edge
              // (the right in Arabic), as in [UsaydTextField.ltr].
              textDirection: TextDirection.ltr,
              textAlign: context.startAlign,
              cursorColor: c.focus,
              style: t.body.copyWith(
                color: c.tx,
                letterSpacing: _revealed ? 0.4 : 2.5,
              ),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsetsDirectional.fromSTEB(
                  glyph == null ? UsaydSpace.s14 : UsaydSpace.s10,
                  UsaydSpace.s12,
                  UsaydSpace.s4,
                  UsaydSpace.s12,
                ),
              ),
            ),
          ),
        ),
        if (focused && _capsLock) const _CapsLockNotice(),
        if (error != null || w.helperText != null)
          FieldMessage(error: error, helper: w.helperText),
        if (w.rules.isNotEmpty)
          _PasswordRequirements(rules: w.rules, value: _controller.text),
      ],
    );
  }
}
