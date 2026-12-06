part of '../list_row.dart';

/// 40 px round icon disc (`.u-ico`): ink glyph on a sand disc.
class _ListRowIconBox extends StatelessWidget {
  const _ListRowIconBox({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return ExcludeSemantics(
      child: Container(
        width: UsaydSize.iconBox,
        height: UsaydSize.iconBox,
        decoration: BoxDecoration(
          color: c.bgSubtle,
          shape: BoxShape.circle,
          border: Border.all(color: c.line),
        ),
        child: Icon(icon, size: UsaydSize.iconM, color: c.tx),
      ),
    );
  }
}
