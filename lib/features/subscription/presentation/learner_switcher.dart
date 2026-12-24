import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../guardian/domain/entities/guardian_entities.dart';
import '../domain/entities/learner_ref.dart';
import 'learner_chips.dart';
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
                        : _choices(
                            context,
                            children.data,
                            chosen.data,
                            failed.data,
                          ),
                  ),
            ),
      );

  Widget _choices(
    BuildContext context,
    List<GuardianChild> children,
    LearnerRef? chosen,
    bool failed,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: UsaydSpace.s8,
    children: [
      LearnerChips(
        title: context.l10n.switcherTitle,
        children: children,
        chosen: chosen,
        failed: failed,
        onSelf: viewModel.pickSelf,
        onPick: viewModel.pick,
        canPick: (c) => c.canEnrol,
        onRetry: () => unawaited(viewModel.load()),
      ),
      for (final c in children)
        if (!c.canEnrol)
          Text(
            context.l10n.switcherNeedsApproval(c.name),
            style: context.type.caption.copyWith(color: context.tokens.tx2),
          ),
    ],
  );
}
