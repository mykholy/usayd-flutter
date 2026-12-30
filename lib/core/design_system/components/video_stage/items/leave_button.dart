part of '../video_stage.dart';

/// Red “Leave lesson” pill (`.u-ctrl.end`).
class _LeaveButton extends StatelessWidget {
  const _LeaveButton({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Semantics(
      button: true,
      label: label,
      onTap: onPressed,
      excludeSemantics: true,
      child: Material(
        color: c.err,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
        child: InkWell(
          borderRadius: BorderRadius.circular(UsaydRadius.full),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: context.mode.minTarget > 48
                  ? context.mode.minTarget
                  : 48,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: UsaydSpace.s8,
                children: [
                  Icon(
                    UsaydIcons.phoneOff,
                    size: UsaydSize.iconM,
                    color: c.onErr,
                  ),
                  Flexible(
                    child: Text(
                      label,
                      style: context.type.labelS.copyWith(color: c.onErr),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
