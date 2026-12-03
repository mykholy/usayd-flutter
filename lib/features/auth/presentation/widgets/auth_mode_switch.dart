import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../core/routing/app_route.dart';

/// Sign in / Create account switch at the top of the auth sheet.
class AuthModeSwitch extends StatelessWidget {
  const AuthModeSwitch({super.key, required this.registering});

  final bool registering;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SegmentedControl<bool>(
      expand: true,
      selected: registering,
      onChanged: (register) {
        if (register == registering) return;
        context.go(register ? AppRoute.register : AppRoute.auth);
      },
      options: [
        SegmentOption(value: false, label: l10n.loginSubmit),
        SegmentOption(value: true, label: l10n.registerSubmit),
      ],
    );
  }
}
