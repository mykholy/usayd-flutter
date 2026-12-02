part of '../list_row.dart';

/// 40 px rounded icon box (`.u-ico`).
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
          borderRadius: BorderRadius.circular(UsaydRadius.ico),
        ),
        child: Icon(icon, size: UsaydSize.iconM, color: c.tx2),
      ),
    );
  }
}
