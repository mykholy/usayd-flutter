import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';
import '../content_sheet/content_sheet.dart';

part 'items/header_sheet_layout.dart';
part 'items/header_sheet_parent_data.dart';
part 'items/render_header_sheet.dart';
part 'items/sticky_cta.dart';

/// Mobile page: header + overlapping content sheet (26 px overlap),
/// optional sticky CTA and pull-to-refresh. The tab bar belongs to the shell.
///
/// Header and sheet scroll together so large text (×2.0) never clips.
class UsaydMobileScaffold extends StatelessWidget {
  const UsaydMobileScaffold({
    super.key,
    required this.screenId,
    required this.header,
    required this.body,
    this.stickyCta,
    this.onRefresh,
  });

  /// Screen ID from the inventory (`UX-MOBILE-002`); used for analytics/tests.
  final String screenId;
  final Widget header;
  final Widget body;
  final Widget? stickyCta;
  final Future<void> Function()? onRefresh;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    Widget scroll = LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: _HeaderSheetLayout(
          overlap: UsaydSize.sheetOverlap,
          minHeight: constraints.maxHeight,
          header: header,
          sheet: ContentSheet(child: body),
        ),
      ),
    );
    final refresh = onRefresh;
    if (refresh != null) {
      scroll = RefreshIndicator(
        onRefresh: refresh,
        color: tokens.lamp,
        backgroundColor: tokens.bgBrand,
        child: scroll,
      );
    }
    // The light Pro header is paper: dark status-bar icons over it.
    final paperHeader = !tokens.isDark && !context.mode.isKids;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: paperHeader
          ? SystemUiOverlayStyle.dark
          : SystemUiOverlayStyle.light,
      child: Scaffold(
        key: ValueKey('screen-$screenId'),
        backgroundColor: tokens.bgPage,
        body: Column(
          children: [
            Expanded(child: scroll),
            if (stickyCta case final cta?) _StickyCta(child: cta),
          ],
        ),
      ),
    );
  }
}
