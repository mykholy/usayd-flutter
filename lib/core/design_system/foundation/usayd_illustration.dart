import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/token_context.dart';
import '../tokens/usayd_colors.dart';

part 'items/token_color_mapper.dart';

/// Decorative vector illustration (`01_design/assets/illustrations`).
///
/// Always excluded from semantics: meaning lives in the adjacent text.
/// With [themed], light-baked spot colours are remapped to the current
/// tokens so spots follow dark mode (the CSS-variable behaviour of the design).
class UsaydIllustration extends StatelessWidget {
  const UsaydIllustration(
    this.asset, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.themed = false,
  });

  final String asset;
  final double? width;
  final double? height;
  final BoxFit fit;
  final bool themed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final loader = SvgAssetLoader(
      asset,
      colorMapper: themed && tokens.isDark ? _TokenColorMapper(tokens) : null,
    );
    return ExcludeSemantics(
      child: SvgPicture(
        loader,
        width: width,
        height: height,
        fit: fit,
        excludeFromSemantics: true,
      ),
    );
  }
}
