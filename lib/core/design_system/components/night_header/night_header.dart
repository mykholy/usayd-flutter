import 'package:material_ui/material_ui.dart';

import '../../foundation/brand_mark.dart';
import '../../foundation/night_surface.dart';
import '../../foundation/paper_surface.dart';
import '../../foundation/surface_tone.dart';
import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_mode_tokens.dart';
import '../../tokens/usayd_spacing.dart';
import '../glass_icon_button/glass_icon_button.dart';

part 'items/header_bar.dart';
part 'items/header_title.dart';

/// Screen header with an optional [hero]. Bottom padding 38 so the sheet
/// overlaps by 26.
///
/// Pro light: [PaperSurface] (paper + doodles, ink text, white round
/// controls). Pro dark: ink [NightSurface]. Kids: green night + gold glow.
/// [photo] shows only on night surfaces.
class NightHeader extends StatelessWidget {
  const NightHeader({
    super.key,
    required this.title,
    this.onBack,
    this.actions = const [],
    this.hero,
    this.titleIsScreenHeading = true,
    this.photo,
    this.photoAlignment = Alignment.center,
  });

  /// Optional night-tinted photograph behind the header (see [NightSurface]).
  final ImageProvider? photo;
  final Alignment photoAlignment;

  final String title;

  /// Shows a back control instead of the brand mark (pushed routes).
  final VoidCallback? onBack;

  /// Trailing glass controls (theme toggle, notifications/help).
  final List<Widget> actions;
  final Widget? hero;

  /// When false the hero carries the screen heading instead of the title.
  final bool titleIsScreenHeading;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    final variant = context.mode.header;
    const bottom = UsaydSize.headerBottomPad;
    final content = Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        UsaydSpace.gutter,
        top + UsaydSpace.s10,
        UsaydSpace.gutter,
        bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _HeaderBar(
            title: title,
            onBack: onBack,
            actions: actions,
            heading: titleIsScreenHeading,
          ),
          if (hero case final h?)
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                UsaydSpace.s4,
                UsaydSpace.s12,
                UsaydSpace.s4,
                UsaydSpace.s4,
              ),
              child: h,
            ),
        ],
      ),
    );
    final paper = variant == HeaderVariant.pro && !context.tokens.isDark;
    if (paper) return PaperSurface(child: content);
    return NightSurface(
      variant: variant,
      photo: photo,
      photoAlignment: photoAlignment,
      child: content,
    );
  }
}
