part of '../splash_screen.dart';

/// Mark + wordmark, «لتحفيظ القرآن الكريم» / QURAN ACADEMY, divider and
/// tagline rising in at 1.0–1.3 s. The mark is never mirrored.
class _SplashWordmark extends StatelessWidget {
  const _SplashWordmark({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.type;
    final arabic = context.isArabic;
    return Semantics(
      label: l10n.appName,
      container: true,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final v = animation.value;
          final rise = ((v - 0.77) / 0.23).clamp(0.0, 1.0);
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: UsaydSpace.s14,
                children: [
                  ExcludeSemantics(
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: CustomPaint(
                        size: const Size.square(120),
                        painter: _SplashMarkPainter(v),
                      ),
                    ),
                  ),
                  Opacity(
                    opacity: rise,
                    child: Transform.translate(
                      offset: Offset(0, 14 * (1 - rise)),
                      child: Column(
                        spacing: UsaydSpace.s10,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.appName,
                              textAlign: TextAlign.center,
                              style: t.h1.copyWith(
                                fontSize: 38,
                                height: 52 / 38,
                                color: UsaydPalette.nightText,
                              ),
                            ),
                          ),
                          Text(
                            l10n.splashSubtitle,
                            style: t.labelS.copyWith(
                              color: UsaydPalette.nightLamp,
                              fontSize: arabic ? 15 : 11.5,
                              letterSpacing: arabic ? 0 : 11.5 * 0.34,
                            ),
                          ),
                          Container(
                            width: 56,
                            height: 2,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(2),
                              gradient: LinearGradient(
                                colors: [
                                  UsaydPalette.nightLamp.withValues(alpha: 0),
                                  UsaydPalette.nightLamp,
                                  UsaydPalette.nightLamp.withValues(alpha: 0),
                                ],
                              ),
                            ),
                          ),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 280),
                            child: Text(
                              l10n.splashTagline,
                              textAlign: TextAlign.center,
                              style: t.bodyS.copyWith(
                                fontSize: 15,
                                height: 26 / 15,
                                color: UsaydPalette.nightText2,
                              ),
                            ),
                          ),
                        ],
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
