part of '../usayd_mobile_scaffold.dart';

/// Glass bar pinned above the tab bar (`.u-mcta`).
class _StickyCta extends StatelessWidget {
  const _StickyCta({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.glass,
        border: Border(top: BorderSide(color: tokens.line)),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          UsaydSpace.gutter,
          UsaydSpace.s10,
          UsaydSpace.gutter,
          UsaydSpace.s10 + bottom,
        ),
        child: child,
      ),
    );
  }
}
