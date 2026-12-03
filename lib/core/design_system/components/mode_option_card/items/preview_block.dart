part of '../mode_option_card.dart';

class _PreviewBlock extends StatelessWidget {
  const _PreviewBlock({required this.color, required this.radius, this.height});

  final Color color;
  final double radius;
  final double? height;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}
