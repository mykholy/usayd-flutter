import 'package:material_ui/material_ui.dart';

import '../../foundation/night_surface.dart';
import '../../foundation/usayd_illustration.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_mode_tokens.dart';
import '../../tokens/usayd_spacing.dart';

/// Compact banner: heading + line + spot art. A pastel [panel] on paper in
/// light mode; the night surface in dark mode.
class NightBanner extends StatelessWidget {
  const NightBanner({
    super.key,
    required this.title,
    required this.body,
    required this.illustration,
    this.isScreenHeading = true,
    this.panel,
  });

  final String title;
  final String body;
  final String illustration;
  final bool isScreenHeading;

  /// Panel colour in light mode, usually a soft status background
  /// (`okBg`, `warnBg`…). Cream when omitted.
  final Color? panel;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final row = _BannerRow(
      title: title,
      body: body,
      illustration: illustration,
      isScreenHeading: isScreenHeading,
      night: c.isDark,
    );
    final radius = BorderRadius.circular(UsaydRadius.lg);
    if (c.isDark) {
      return NightSurface(
        variant: HeaderVariant.pro,
        borderRadius: radius,
        child: row,
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: panel ?? c.bgAccentSoft,
        borderRadius: radius,
      ),
      child: row,
    );
  }
}

class _BannerRow extends StatelessWidget {
  const _BannerRow({
    required this.title,
    required this.body,
    required this.illustration,
    required this.isScreenHeading,
    required this.night,
  });

  final String title;
  final String body;
  final String illustration;
  final bool isScreenHeading;
  final bool night;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    return Padding(
      padding: const EdgeInsets.all(UsaydSpace.s16),
      child: Row(
        spacing: UsaydSpace.s10,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: UsaydSpace.s4,
              children: [
                Semantics(
                  header: isScreenHeading,
                  child: Text(
                    title,
                    style: t.h3.copyWith(
                      color: night ? c.txOnBrand : c.tx,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  body,
                  style: t.bodyS.copyWith(color: night ? c.txOnBrand2 : c.tx2),
                ),
              ],
            ),
          ),
          UsaydIllustration(illustration, width: 104, height: 78, themed: true),
        ],
      ),
    );
  }
}
