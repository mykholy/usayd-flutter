import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../guardian/domain/entities/guardian_entities.dart';
import '../domain/entities/learner_ref.dart';
import 'view_models/learner_switcher_view_model.dart';

/// USYD-783 · “Buying for”: myself or one of the guardian's children. Shows
/// nothing when there are none. A child without an approved lessons consent
/// is listed but cannot be picked, with the reason under the chips.
class LearnerSwitcher extends StatefulWidget {
  const LearnerSwitcher({super.key});

  @override
  State<LearnerSwitcher> createState() => _LearnerSwitcherState();
}

class _LearnerSwitcherState extends State<LearnerSwitcher> {
  final viewModel = sl<LearnerSwitcherViewModel>();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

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
              builder: (context, children) =>
                  BlocBuilder<
                    GenericCubit<LearnerRef?>,
                    GenericCubitState<LearnerRef?>
                  >(
                    bloc: viewModel.draft.forChild,
                    builder: (context, chosen) =>
                        children.data.isEmpty && !failed.data
                        ? const SizedBox.shrink()
                        : _Chips(
                            viewModel: viewModel,
                            children: children.data,
                            chosen: chosen.data,
                            failed: failed.data,
                          ),
                  ),
            ),
      );
}

class _Chips extends StatelessWidget {
  const _Chips({
    required this.viewModel,
    required this.children,
    required this.chosen,
    required this.failed,
  });

  final LearnerSwitcherViewModel viewModel;
  final List<GuardianChild> children;
  final LearnerRef? chosen;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: UsaydSpace.s8,
      children: [
        Text(l10n.switcherTitle, style: context.type.label),
        Wrap(
          spacing: UsaydSpace.s8,
          runSpacing: UsaydSpace.s8,
          children: [
            ChoiceChip(
              key: const ValueKey('switcher-self'),
              label: Text(l10n.switcherSelf),
              selected: chosen == null,
              onSelected: (_) => viewModel.pickSelf(),
            ),
            if (failed && chosen != null)
              ChoiceChip(
                key: ValueKey('switcher-${chosen!.id}'),
                label: Text(chosen!.name),
                selected: true,
                onSelected: (_) {},
              ),
            for (final c in children)
              ChoiceChip(
                key: ValueKey('switcher-${c.id}'),
                label: Text(c.name),
                selected: chosen?.id == c.id,
                onSelected: c.canEnrol ? (_) => viewModel.pick(c) : null,
              ),
          ],
        ),
        if (failed)
          UsaydButton(
            key: const ValueKey('switcher-retry'),
            label: l10n.stateRetry,
            variant: UsaydButtonVariant.secondary,
            onPressed: () => unawaited(viewModel.load()),
          ),
        for (final c in children)
          if (!c.canEnrol)
            Text(
              l10n.switcherNeedsApproval(c.name),
              style: context.type.caption.copyWith(color: context.tokens.tx2),
            ),
      ],
    );
  }
}
