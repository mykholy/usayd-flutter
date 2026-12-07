part of '../onboarding_screen.dart';

/// Illustration on a tinted doodle panel, then a handwritten kicker, a bold
/// heading and the body. While the pager moves, the art slides slower than
/// the page (parallax) and the text fades and drifts, so pages feel layered.
/// Scrolls when large text needs the room.
class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.slide,
    required this.index,
    required this.pager,
  });

  final _OnboardingSlide slide;
  final int index;
  final PageController pager;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final still = !context.motion.enabled;
    final dir = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    return LayoutBuilder(
      builder: (context, box) => AnimatedBuilder(
        animation: pager,
        builder: (context, _) {
          final page = pager.hasClients ? (pager.page ?? index) : index;
          final delta = still ? 0.0 : (page - index).clamp(-1.0, 1.0);
          final artHeight = (box.maxHeight * 0.55).clamp(170, 380).toDouble();
          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Transform.translate(
                    offset: Offset(delta * 90 * dir, 0),
                    child: Opacity(
                      opacity: (1 - delta.abs() * 0.8).clamp(0, 1).toDouble(),
                      child: _OnboardingArt(
                        slide: slide,
                        height: artHeight,
                        phase: index,
                      ),
                    ),
                  ),
                  Transform.translate(
                    offset: Offset(delta * -36 * dir, 0),
                    child: Opacity(
                      opacity: (1 - delta.abs() * 1.4).clamp(0, 1).toDouble(),
                      child: Padding(
                        padding: EdgeInsets.only(bottom: box.maxHeight * 0.06),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              slide.kicker,
                              style: context.type.hand.copyWith(
                                color: c.txAccent,
                                fontSize: 24,
                              ),
                            ),
                            Semantics(
                              header: true,
                              child: Text(
                                slide.title,
                                style: context.type.h1.copyWith(height: 1.35),
                              ),
                            ),
                            const SizedBox(height: UsaydSpace.s10),
                            Text(
                              slide.body,
                              style: context.type.bodyL.copyWith(color: c.tx2),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// A rounded tinted panel with the doodle wallpaper; the illustration floats
/// gently over it.
class _OnboardingArt extends StatelessWidget {
  const _OnboardingArt({
    required this.slide,
    required this.height,
    required this.phase,
  });

  final _OnboardingSlide slide;
  final double height;
  final int phase;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: UsaydSpace.s12),
      child: Container(
        height: height,
        decoration: BoxDecoration(
          color: slide.tint,
          borderRadius: BorderRadius.circular(UsaydRadius.xl),
          border: Border.all(color: c.line),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(UsaydRadius.xl),
          child: CustomPaint(
            painter: DoodlePatternPainter(
              color: c.tx.withValues(alpha: 0.07),
              textDirection: Directionality.of(context),
            ),
            child: Center(
              child: _OnboardingFloat(
                phase: phase,
                child: UsaydIllustration(
                  slide.art,
                  themed: true,
                  height: height * 0.86,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
