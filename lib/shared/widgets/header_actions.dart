import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/blocs/app_preferences_cubit/app_preferences_cubit.dart';
import '../../core/design_system/design_system.dart';

/// Trailing header controls: theme toggle + one destination control
/// (notifications & settings, help, my stars…).
class HeaderActions extends StatelessWidget {
  const HeaderActions({
    super.key,
    required this.icon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final String label;

  /// Destination of the second control.
  final String route;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: UsaydSpace.s8,
      children: [
        GlassIconButton(
          icon: dark ? UsaydIcons.sun : UsaydIcons.moon,
          label: context.l10n.commonThemeToggle,
          onPressed: () => context.read<AppPreferencesCubit>().toggleTheme(
            Theme.of(context).brightness,
          ),
        ),
        GlassIconButton(
          icon: icon,
          label: label,
          onPressed: () => context.go(route),
        ),
      ],
    );
  }
}
