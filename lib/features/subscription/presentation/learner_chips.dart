import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/design_system.dart';
import '../../guardian/domain/entities/guardian_entities.dart';
import '../domain/entities/learner_ref.dart';

/// USYD-783 · “myself” and one chip per child, with a retry when the children
/// could not be read. A null callback, or a child [canPick] refuses, shows the
/// chip disabled.
class LearnerChips extends StatelessWidget {
  const LearnerChips({
    super.key,
    required this.title,
    required this.children,
    required this.chosen,
    required this.failed,
    required this.onSelf,
    required this.onPick,
    required this.onRetry,
    this.canPick,
    this.selfLabel,
  });

  final String title;

  /// The first chip; “Myself” when not said.
  final String? selfLabel;
  final List<GuardianChild> children;
  final LearnerRef? chosen;
  final bool failed;
  final VoidCallback? onSelf;
  final void Function(GuardianChild)? onPick;
  final VoidCallback? onRetry;
  final bool Function(GuardianChild)? canPick;

  @override
  Widget build(BuildContext context) {
    final current = chosen;
    final pick = onPick;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: UsaydSpace.s8,
      children: [
        Text(title, style: context.type.label),
        Wrap(
          spacing: UsaydSpace.s8,
          runSpacing: UsaydSpace.s8,
          children: [
            ChoiceChip(
              key: const ValueKey('switcher-self'),
              label: Text(selfLabel ?? context.l10n.switcherSelf),
              selected: current == null,
              onSelected: onSelf == null ? null : (_) => onSelf!(),
            ),
            // The list failed: the chosen child must still be visible.
            if (failed &&
                current != null &&
                !children.any((c) => c.id == current.id))
              ChoiceChip(
                key: ValueKey('switcher-${current.id}'),
                label: Text(current.name),
                selected: true,
                onSelected: (_) {},
              ),
            for (final c in children)
              ChoiceChip(
                key: ValueKey('switcher-${c.id}'),
                label: Text(c.name),
                selected: current?.id == c.id,
                onSelected: pick != null && (canPick?.call(c) ?? true)
                    ? (_) => pick(c)
                    : null,
              ),
          ],
        ),
        if (failed)
          UsaydButton(
            key: const ValueKey('switcher-retry'),
            label: context.l10n.stateRetry,
            variant: UsaydButtonVariant.secondary,
            onPressed: onRetry,
          ),
      ],
    );
  }
}
