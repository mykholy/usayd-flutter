part of '../video_stage.dart';

/// 48 px round control (`.u-ctrl`) with toggled semantics.
class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.toggled,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final bool? toggled;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final on = toggled ?? false;
    final size = context.mode.minTarget > 48 ? context.mode.minTarget : 48.0;
    return Semantics(
      button: true,
      toggled: toggled,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: Material(
          color: on ? c.act : c.bgPage,
          shape: CircleBorder(side: BorderSide(color: c.line)),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onPressed,
            child: SizedBox.square(
              dimension: size,
              child: Icon(
                icon,
                size: UsaydSize.iconM,
                color: on ? c.onAct : c.tx,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
