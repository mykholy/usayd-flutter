import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../field_label/field_label.dart';
import '../field_message/field_message.dart';
import '../field_shell/field_shell.dart';

/// One option of a [UsaydSelectField].
class SelectOption<T> {
  const SelectOption({required this.value, required this.label});

  final T value;
  final String label;
}

/// Select field on the shared premium [FieldShell]: label above, 52 px,
/// focus border + halo, chevron tile, error with icon below.
class UsaydSelectField<T> extends StatefulWidget {
  const UsaydSelectField({
    super.key,
    required this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.required = false,
    this.errorText,
  });

  final String label;
  final List<SelectOption<T>> options;
  final T? value;
  final ValueChanged<T?>? onChanged;
  final bool required;
  final String? errorText;

  @override
  State<UsaydSelectField<T>> createState() => _UsaydSelectFieldState<T>();
}

class _UsaydSelectFieldState<T> extends State<UsaydSelectField<T>> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final error = widget.errorText;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s6,
      children: [
        FieldLabel(text: widget.label, required: widget.required),
        Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onFocusChange: (v) => setState(() => _focused = v),
          child: FieldShell(
            focused: _focused,
            hasError: error != null,
            enabled: widget.onChanged != null,
            child: Semantics(
              label: widget.label,
              hint: error,
              child: DropdownButtonFormField<T>(
                initialValue: widget.value,
                isExpanded: true,
                onChanged: widget.onChanged,
                borderRadius: BorderRadius.circular(UsaydRadius.md),
                dropdownColor: c.bgRaised,
                style: t.body.copyWith(color: c.tx),
                icon: Padding(
                  padding: const EdgeInsetsDirectional.only(end: UsaydSpace.s4),
                  child: Icon(
                    UsaydIcons.chevronDown,
                    size: UsaydSize.iconM - 2,
                    color: _focused ? c.txAccent : c.tx2,
                  ),
                ),
                items: [
                  for (final o in widget.options)
                    DropdownMenuItem<T>(value: o.value, child: Text(o.label)),
                ],
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsetsDirectional.fromSTEB(
                    UsaydSpace.s16,
                    UsaydSpace.s10,
                    UsaydSpace.s8,
                    UsaydSpace.s10,
                  ),
                ),
              ),
            ),
          ),
        ),
        if (error != null) FieldMessage(error: error),
      ],
    );
  }
}
