part of '../mode_option_card.dart';

/// 64 × 84 mini mock of the style (`.u-modeprev`).
class _ModePreview extends StatelessWidget {
  const _ModePreview({required this.kind});

  final ModePreviewKind kind;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final (bg, block, cta, radius) = switch (kind) {
      ModePreviewKind.kids => (
        UsaydPalette.kidsHills,
        c.txOnBrand.withValues(alpha: 0.28),
        UsaydPalette.kidsGold,
        10.0,
      ),
      ModePreviewKind.pro => (
        c.bgBrand,
        c.txOnBrand.withValues(alpha: 0.16),
        c.lamp,
        6.0,
      ),
    };
    return ExcludeSemantics(
      child: Container(
        width: 64,
        height: 84,
        padding: const EdgeInsets.all(UsaydSpace.s8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(UsaydRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 5,
          children: [
            FractionallySizedBox(
              widthFactor: 0.7,
              child: _PreviewBlock(color: block, height: 12, radius: radius),
            ),
            Expanded(
              child: _PreviewBlock(color: block, radius: radius),
            ),
            _PreviewBlock(color: cta, height: 14, radius: UsaydRadius.full),
          ],
        ),
      ),
    );
  }
}
