import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';

/// Waiting for the server inside a lesson-change sheet.
class ChangeLoading extends StatelessWidget {
  const ChangeLoading({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.all(UsaydSpace.s24),
    child: Center(child: CircularProgressIndicator.adaptive()),
  );
}
