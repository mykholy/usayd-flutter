part of '../app_gate_screen.dart';

/// The page both gates share: the mark, a badge with the gate's icon, a
/// heading, the details and one action at the bottom. Paper in light Pro,
/// the Night surface in dark and in Kids. Scrolls when text is large.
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
    final content = _GateBody(
      icon: icon,
      title: title,
      body: body,
      action: action,
      details: details,
      footnote: footnote,
    );
    final paper =
        !context.tokens.isDark && context.mode.header == HeaderVariant.pro;
    return paper ? PaperSurface(child: content) : NightSurface(child: content);
  }
}

/// Built under the surface, so its colours follow paper or night.
class _GateBody extends StatelessWidget {
  const _GateBody({
    required this.icon,
    required this.title,
    required this.body,
    required this.action,
    required this.details,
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
    final night = context.onNight;
    final note = footnote;
    return SafeArea(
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
                      BrandMark(onNight: night),
                      Flexible(
                        child: Text(
                          context.l10n.appName,
                          style: t.h3.copyWith(
                            color: context.surfaceTx,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  if (night)
                    ArchFrame(
                      width: 112,
                      height: 136,
                      frameColor: c.lamp,
                      fill: UsaydPalette.glassFill,
                      child: UsaydIcon(icon, size: 40, color: c.lamp),
                    )
                  else
                    DoodleBadge(
                      icon: icon,
                      blob: c.lamp.withValues(alpha: 0.5),
                      size: 124,
                    ),
                  Semantics(
                    header: true,
                    liveRegion: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: t.h2.copyWith(color: context.surfaceTx),
                    ),
                  ),
                  Text(
                    body,
                    textAlign: TextAlign.center,
                    style: t.body.copyWith(color: context.surfaceTx2),
                  ),
                  ...details,
                  const Spacer(),
                  action,
                  if (note != null)
                    Text(
                      note,
                      textAlign: TextAlign.center,
                      style: t.bodyS.copyWith(color: context.surfaceTx2),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A small pill: a version or the expected end time. Glass on night, white
/// with a hairline on paper.
class _GatePill extends StatelessWidget {
  const _GatePill({required this.label, this.icon, this.strong = false});

  final String label;
  final IconData? icon;

  /// Emphasised outline for the value that matters (the required version).
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final night = context.onNight;
    final glyph = icon;
    final edge = strong
        ? (night ? c.lamp : c.act)
        : (night ? UsaydPalette.glassBorderSoft : c.line);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: night ? UsaydPalette.glassFill : c.bgRaised,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
        border: Border.all(color: edge, width: strong && !night ? 1.5 : 1),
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
              UsaydIcon(
                glyph,
                size: UsaydSize.iconS,
                color: night ? c.lamp : c.txAccent,
              ),
            Flexible(
              child: Text(
                label,
                style: context.type.labelS.copyWith(
                  color: strong && night ? c.lamp : context.surfaceTx,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
