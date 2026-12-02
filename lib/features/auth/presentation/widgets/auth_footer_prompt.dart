import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

/// “Have an account? Log in” / “New here? Create a learner account” line
/// under the auth card. Wraps at large text scales.
class AuthFooterPrompt extends StatelessWidget {
  const AuthFooterPrompt({
    super.key,
    required this.prompt,
    required this.action,
    required this.onPressed,
  });

  final String prompt;
  final String action;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: UsaydSpace.s4,
    children: [
      Text(
        prompt,
        style: context.type.bodyS.copyWith(color: context.tokens.tx2),
      ),
      UsaydLink(label: action, onPressed: onPressed),
    ],
  );
}
