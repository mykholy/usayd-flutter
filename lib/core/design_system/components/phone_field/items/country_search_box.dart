part of '../phone_field.dart';

/// Search input: subtle fill, search icon at the start, visible focus.
class _SearchBox extends StatelessWidget {
  const _SearchBox({
    required this.controller,
    required this.focusNode,
    required this.hint,
    required this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final String hint;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(UsaydRadius.md),
      borderSide: BorderSide(color: color, width: width),
    );
    return TextField(
      controller: controller,
      focusNode: focusNode,
      onChanged: onChanged,
      textInputAction: TextInputAction.search,
      style: context.type.body.copyWith(color: c.tx),
      cursorColor: c.focus,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: context.type.body.copyWith(color: c.tx3),
        filled: true,
        fillColor: c.bgSubtle,
        isDense: true,
        prefixIcon: Icon(
          UsaydIcons.search,
          size: UsaydSize.iconM,
          color: c.tx2,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: UsaydSpace.s12,
          vertical: UsaydSpace.s14,
        ),
        border: border(c.bgSubtle, 1),
        enabledBorder: border(c.bgSubtle, 1),
        focusedBorder: border(c.focus, UsaydSize.focusRing),
      ),
    );
  }
}
