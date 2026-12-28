import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../guardian/domain/entities/guardian_entities.dart';
import '../domain/entities/learner_ref.dart';
import 'learner_chips.dart';
import 'view_models/billing_learner_view_model.dart';

/// USYD-783 · the chips above “My subscription”. Nothing is shown to someone
/// with no children.
class BillingLearnerSwitcher extends StatelessWidget {
  const BillingLearnerSwitcher({
    super.key,
    required this.viewModel,
    required this.chosen,
    required this.enabled,
    required this.onChanged,
  });

  final BillingLearnerViewModel viewModel;
  final LearnerRef? chosen;

  /// Offline a switch would throw away the last good view.
  final bool enabled;
  final void Function(LearnerRef?) onChanged;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
        bloc: viewModel.failed,
        builder: (context, failed) =>
            BlocBuilder<
              GenericCubit<List<GuardianChild>>,
              GenericCubitState<List<GuardianChild>>
            >(
              bloc: viewModel.children,
              builder: (context, children) {
                if (children.data.isEmpty && !failed.data) {
                  return const SizedBox.shrink();
                }
                final blocked = children.data.any(
                  (c) => c.id == chosen?.id && !c.canEnrol,
                );
                return Padding(
                  padding: const EdgeInsets.only(bottom: UsaydSpace.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: UsaydSpace.s8,
                    children: [
                      LearnerChips(
                        title: context.l10n.switcherViewing,
                        selfLabel: context.l10n.switcherOwn,
                        children: children.data,
                        chosen: chosen,
                        failed: failed.data,
                        onSelf: enabled ? () => onChanged(null) : null,
                        onPick: enabled
                            ? (c) =>
                                  onChanged(LearnerRef(id: c.id, name: c.name))
                            : null,
                        onRetry: viewModel.load,
                      ),
                      if (blocked)
                        Text(
                          context.l10n.switcherNeedsApproval(chosen!.name),
                          style: context.type.caption.copyWith(
                            color: context.tokens.tx2,
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
      );
}
