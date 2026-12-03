part of '../night_header.dart';

class _HeaderTitle extends StatelessWidget {
  const _HeaderTitle({required this.title, required this.heading});

  final String title;
  final bool heading;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = context.type.title;
    return Semantics(
      header: heading,
      child: Text(
        title,
        textAlign: TextAlign.center,
        style: style.copyWith(color: tokens.txOnBrand),
      ),
    );
  }
}
