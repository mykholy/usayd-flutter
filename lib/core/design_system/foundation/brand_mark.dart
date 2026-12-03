import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../constants/asset_paths.dart';

/// Official Usayd mark. Never mirrored, recoloured or shadowed (`BRAND.md`).
/// Minimum size 24 px.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 28, this.onNight = true});

  final double size;

  /// Reverse mark on night surfaces; colour mark on parchment.
  final bool onNight;

  @override
  Widget build(BuildContext context) {
    final asset = onNight ? UsaydAssets.markReverse : UsaydAssets.markColor;
    return ExcludeSemantics(
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SvgPicture.asset(asset, width: size, height: size),
      ),
    );
  }
}
