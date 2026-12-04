import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../field_label/field_label.dart';
import '../field_message/field_message.dart';
import '../field_shell/field_leading_icon.dart';
import '../field_shell/field_shell.dart';

/// Premium icon field (`.u-inwrap.has-ic`): label above, 52 px shell with a
/// leading icon tile that lights up on focus, focus border + halo, helper or
/// error below (linked for screen readers). Passwords use [PasswordField].
class UsaydTextField extends StatefulWidget {
  const UsaydTextField({
    super.key,
    required this.label,
    this.controller,
    this.focusNode,
    this.hint,
    this.icon,
    this.required = false,
    this.errorText,
    this.helperText,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.maxLines = 1,
    this.ltr = false,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
  });

  final String label;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String? hint;
  final IconData? icon;
  final bool required;
  final String? errorText;
  final String? helperText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final int maxLines;

  /// Latin content (email, phone, codes). The typed text keeps
  /// left-to-right order in both languages, so `name@mail.com` never shows
  /// as `@name` while typing, but the field still starts at the app's start
  /// edge: the right in Arabic, the left in English (USYD-751).
  final bool ltr;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  State<UsaydTextField> createState() => _UsaydTextFieldState();
}

class _UsaydTextFieldState extends State<UsaydTextField> {
  FocusNode? _ownFocus;

  FocusNode get _focus => widget.focusNode ?? (_ownFocus ??= FocusNode());

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() {});

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    _ownFocus?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final w = widget;
    final c = context.tokens;
    final t = context.type;
    final focused = _focus.hasFocus;
    final error = w.errorText;
    final multiline = w.maxLines > 1;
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
          multiline: multiline,
          leading: glyph == null
              ? null
              : FieldLeadingIcon(
                  icon: glyph,
                  focused: focused,
                  hasError: error != null,
                ),
          child: Row(
            crossAxisAlignment: multiline
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Semantics(
                  label: w.label,
                  hint: error ?? w.helperText,
                  textField: true,
                  child: TextField(
                    controller: w.controller,
                    focusNode: _focus,
                    enabled: w.enabled,
                    keyboardType: w.keyboardType,
                    textInputAction: w.textInputAction,
                    autofillHints: w.autofillHints,
                    maxLines: w.maxLines,
                    minLines: multiline ? 3 : null,
                    onChanged: w.onChanged,
                    onSubmitted: w.onSubmitted,
                    textDirection: w.ltr ? TextDirection.ltr : null,
                    textAlign: w.ltr ? context.startAlign : TextAlign.start,
                    cursorColor: c.focus,
                    style: t.body.copyWith(color: c.tx),
                    decoration: InputDecoration(
                      hintText: w.hint,
                      hintStyle: t.body.copyWith(color: c.tx3),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsetsDirectional.fromSTEB(
                        glyph == null ? UsaydSpace.s14 : UsaydSpace.s10,
                        UsaydSpace.s12,
                        UsaydSpace.s14,
                        UsaydSpace.s12,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        if (error != null || w.helperText != null)
          FieldMessage(error: error, helper: w.helperText),
      ],
    );
  }
}
