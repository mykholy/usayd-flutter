part of '../home_showcase.dart';

/// Bento shortcut tile: filled with its [tone] (pastel, ink or yellow), a
/// doodle badge and an arrow disc on top, a bold label (and optional
/// [subtitle]) at the bottom. The whole tile is one button.
class HomeShortcutTile extends StatelessWidget {
  const HomeShortcutTile({
    super.key,
    required this.label,
    required this.icon,
    required this.tone,
    required this.onTap,
    this.subtitle,
    this.badgeSize = 48,
  });

  final String label;
  final IconData icon;
  final HomeTone tone;
  final VoidCallback onTap;

  /// Short live detail under the label (“3 reviews due”).
  final String? subtitle;
  final double badgeSize;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final (fill, text) = tone.colors(c);
    final ink = tone == HomeTone.ink;
    final blob = ink
        ? c.txOnBrand.withValues(alpha: 0.12)
        : c.bgRaised.withValues(alpha: c.isDark ? 0.10 : 0.75);
    final glyph = ink
        ? c.lamp
        : text == c.onLamp
        ? c.onLamp
        : c.tx;
    final disc = ink
        ? c.txOnBrand.withValues(alpha: 0.12)
        : c.bgRaised.withValues(alpha: c.isDark ? 0.14 : 1);
    final radius = BorderRadius.circular(context.mode.cardRadius);
    final detail = subtitle;
    return Semantics(
      button: true,
      label: detail == null ? label : '$label. $detail',
      onTap: onTap,
      excludeSemantics: true,
      child: UsaydFocusRing(
        radius: context.mode.cardRadius,
        child: Material(
          color: fill,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: ink && c.isDark ? BorderSide(color: c.line) : BorderSide.none,
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 128),
              padding: const EdgeInsets.all(UsaydSpace.s14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DoodleBadge(
                        icon: icon,
                        blob: blob,
                        size: badgeSize,
                        color: glyph,
                      ),
                      const Spacer(),
                      Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: disc,
                          shape: BoxShape.circle,
                        ),
                        child: UsaydIcon(
                          UsaydIcons.arrowUpRight,
                          size: UsaydSize.iconS,
                          color: ink ? c.txOnBrand : c.tx,
                          directional: true,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const SizedBox(height: UsaydSpace.s16),
                  Text(
                    label,
                    style: context.type.label.copyWith(
                      color: text == c.onLamp || ink ? text : c.tx,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  if (detail != null)
                    Text(
                      detail,
                      style: context.type.caption.copyWith(
                        color: ink
                            ? c.txOnBrand2
                            : text == c.onLamp
                            ? c.onLamp
                            : c.tx2,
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
