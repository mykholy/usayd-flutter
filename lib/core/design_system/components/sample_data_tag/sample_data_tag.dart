import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_build_scope.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

/// Small dashed “Sample data” pill (`.u-sample`). Rendered only in builds
/// that bind fixture repositories; invisible in production.
class SampleDataTag extends StatelessWidget {
  const SampleDataTag({super.key});

  @override
  Widget build(BuildContext context) {
    if (!UsaydBuildScope.showSampleMarkersOf(context)) {
      return const SizedBox.shrink();
    }
    final c = context.tokens;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: UsaydSpace.s8,
          vertical: 1,
        ),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(UsaydRadius.full),
          border: Border.all(color: c.lineStrong),
        ),
        child: Text(
          context.l10n.commonSampleData,
          style: context.type.caption.copyWith(color: c.tx3),
        ),
      ),
    );
  }
}
