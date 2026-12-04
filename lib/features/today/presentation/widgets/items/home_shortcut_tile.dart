part of '../home_showcase.dart';

/// Shortcut tile (`.z-tile`): zellige badge over a label. The whole tile is
/// one button whose label is the visible text.
class HomeShortcutTile extends StatelessWidget {
  const HomeShortcutTile({
    super.key,
    required this.label,
    required this.icon,
    required this.tone,
    required this.onTap,
    this.badgeSize = 56,
  });

  final String label;
  final IconData icon;
  final HomeTone tone;
  final VoidCallback onTap;
  final double badgeSize;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final (bg, fg) = tone.colors(c);
    final radius = BorderRadius.circular(context.mode.cardRadius);
    return Semantics(
      button: true,
      label: label,
      onTap: onTap,
      excludeSemantics: true,
      child: UsaydFocusRing(
        radius: context.mode.cardRadius,
        child: Material(
          color: c.bgRaised,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: c.line, width: UsaydSize.hairline),
          ),
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: UsaydSpace.s6,
                vertical: UsaydSpace.s12,
              ),
              child: Column(
                spacing: UsaydSpace.s8,
                children: [
                  ZelligeBadge(
                    icon: icon,
                    background: bg,
                    foreground: fg,
                    size: badgeSize,
                  ),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: context.type.label.copyWith(color: c.tx),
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
