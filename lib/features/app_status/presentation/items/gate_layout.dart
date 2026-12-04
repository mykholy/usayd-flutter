part of '../app_gate_screen.dart';

/// The Night page both gates share, like the splash they follow: the mark,
/// an arch with the gate's icon, a heading, the details, one action at the
/// bottom. Scrolls when text is large.
class _GateLayout extends StatelessWidget {
  const _GateLayout({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
    this.details = const [],
    this.footnote,
  });

  final IconData icon;
  final String title;
  final String body;
  final List<Widget> details;
  final Widget action;
  final String? footnote;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final note = footnote;
    return NightSurface(
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Padding(
                padding: const EdgeInsets.all(UsaydSpace.s24),
                child: Column(
                  spacing: UsaydSpace.s16,
                  children: [
                    Row(
                      spacing: UsaydSpace.s10,
                      children: [
                        const BrandMark(),
                        Flexible(
                          child: Text(
                            context.l10n.appName,
                            style: t.title.copyWith(color: c.txOnBrand),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    ArchFrame(
                      width: 112,
                      height: 136,
                      frameColor: c.lamp,
                      fill: UsaydPalette.glassFill,
                      child: UsaydIcon(icon, size: 40, color: c.lamp),
                    ),
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        title,
                        textAlign: TextAlign.center,
                        style: t.h2.copyWith(color: c.txOnBrand),
                      ),
                    ),
                    Text(
                      body,
                      textAlign: TextAlign.center,
                      style: t.body.copyWith(color: c.txOnBrand2),
                    ),
                    ...details,
                    const Spacer(),
                    action,
                    if (note != null)
                      Text(
                        note,
                        textAlign: TextAlign.center,
                        style: t.bodyS.copyWith(color: c.txOnBrand2),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small glass pill: a version or the expected end time.
class _GatePill extends StatelessWidget {
  const _GatePill({required this.label, this.icon, this.strong = false});

  final String label;
  final IconData? icon;

  /// Lamp outline for the value that matters (the required version).
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final glyph = icon;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: UsaydPalette.glassFill,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
        border: Border.all(
          color: strong ? c.lamp : UsaydPalette.glassBorderSoft,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: UsaydSpace.s12,
          vertical: UsaydSpace.s6,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: UsaydSpace.s6,
          children: [
            if (glyph != null)
              UsaydIcon(glyph, size: UsaydSize.iconS, color: c.lamp),
            Flexible(
              child: Text(
                label,
                style: context.type.labelS.copyWith(
                  color: strong ? c.lamp : c.txOnBrand,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
