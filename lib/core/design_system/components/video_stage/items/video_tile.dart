part of '../video_stage.dart';

class _VideoTile extends StatelessWidget {
  const _VideoTile({required this.label, this.small = false});

  final String label;
  final bool small;

  @override
  Widget build(BuildContext context) => Container(
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: UsaydPalette.videoTile,
      borderRadius: BorderRadius.circular(UsaydRadius.ico),
      border: small ? Border.all(color: UsaydPalette.glassBorder) : null,
    ),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: context.type.caption.copyWith(color: UsaydPalette.videoText),
    ),
  );
}
