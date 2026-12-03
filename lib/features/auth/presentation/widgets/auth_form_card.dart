import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

/// Bordered form card for sign-in / sign-up: raised surface, 1.5 px
/// border, 24 radius, `sh2` depth.
class AuthFormCard extends StatelessWidget {
  const AuthFormCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Container(
      padding: const EdgeInsets.all(UsaydSpace.s16),
      decoration: BoxDecoration(
        color: c.bgRaised,
        borderRadius: BorderRadius.circular(UsaydSpace.s24),
        border: Border.all(color: c.line, width: 1.5),
        boxShadow: c.sh2,
      ),
      child: child,
    );
  }
}
