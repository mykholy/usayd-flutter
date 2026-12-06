import 'package:material_ui/material_ui.dart';

import '../tokens/token_context.dart';
import '../tokens/usayd_colors.dart';
import '../tokens/usayd_mode_tokens.dart';
import '../tokens/usayd_spacing.dart';
import 'paper_surface.dart';
import 'surface_tone.dart';

part 'items/star_pattern_painter.dart';

/// Night surface: brand night (or kids green night), lamp radial glow at the
/// top-end corner and a pattern: the 8-point star lattice for Kids, the
/// learning doodles for Pro (as on [PaperSurface]).
/// Used by the mobile header, night banners and night cards.
class NightSurface extends StatelessWidget {
  const NightSurface({
    super.key,
    required this.child,
    this.variant,
    this.borderRadius,
    this.photo,
    this.photoAlignment = Alignment.center,
  });

  final Widget child;

  /// Defaults to the current mode's header variant.
  final HeaderVariant? variant;
  final BorderRadius? borderRadius;

  /// Optional faceless photograph under a strong night tint (≥ 78 %), so
  /// on-brand text keeps its contrast.
  final ImageProvider? photo;
  final Alignment photoAlignment;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final v = variant ?? context.mode.header;
    final isKids = v == HeaderVariant.kids;
    final base = isKids ? tokens.kidsNight : tokens.bgBrand;
    final glow = isKids ? UsaydPalette.kidsHeaderGlow : tokens.lampHalo;
    final glowX = (isKids ? 0.6 : 0.7) * (context.isRtl ? -1 : 1);
    final photo = this.photo;
    // The photo sits under an 80 % tint, so decode it at most at screen
    // width: the full 1280×1707 JPEG would hold ~8.7 MB of memory on every
    // phone, which low-end devices feel.
    final decodeWidth =
        MediaQuery.sizeOf(context).width *
        MediaQuery.devicePixelRatioOf(context);
    final image = photo == null
        ? null
        : ResizeImage.resizeIfNeeded(decodeWidth.ceil(), null, photo);
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: base,
          image: image == null
              ? null
              : DecorationImage(
                  image: image,
                  fit: BoxFit.cover,
                  alignment: photoAlignment,
                  colorFilter: ColorFilter.mode(
                    base.withValues(alpha: 0.8),
                    BlendMode.srcOver,
                  ),
                ),
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment(glowX, isKids ? -1 : -0.8),
              radius: 1.1,
              colors: [glow, glow.withValues(alpha: 0)],
              stops: const [0, 0.65],
            ),
          ),
          child: CustomPaint(
            painter: isKids
                ? const _StarPatternPainter(
                    color: UsaydPalette.starStroke,
                    tile: UsaydSize.patternTile,
                  )
                : DoodlePatternPainter(
                    color: tokens.txOnBrand.withValues(alpha: 0.05),
                    textDirection: Directionality.of(context),
                  ),
            child: SurfaceTone(night: true, child: child),
          ),
        ),
      ),
    );
  }
}
