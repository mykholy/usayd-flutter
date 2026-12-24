import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../domain/entities/guardian_entities.dart';
import 'view_models/ask_guardian_view_model.dart';

part 'items/ask_form.dart';
part 'items/ask_status.dart';

/// “Ask your guardian” (USYD-783): what a child sees where an adult would see
/// a plan or Pay. It sends one invitation, or shows the pending one with
/// Remind. No price, no Pay and no billing is ever built here; a decline shows
/// a kind message and never the reason.
class AskGuardianCard extends StatefulWidget {
  const AskGuardianCard({super.key});

  @override
  State<AskGuardianCard> createState() => _AskGuardianCardState();
}

class _AskGuardianCardState extends State<AskGuardianCard> {
  final viewModel = sl<AskGuardianViewModel>();
  final _contact = TextEditingController();

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  @override
  void dispose() {
    _contact.dispose();
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Column(
      key: const ValueKey('ask-guardian'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        Semantics(
          header: true,
          child: Text(l10n.planGuardianTitle, style: context.type.h2),
        ),
        BlocBuilder<GenericCubit<AskPhase>, GenericCubitState<AskPhase>>(
          bloc: viewModel.phase,
          builder: (context, state) => switch (state.data) {
            AskPhase.loading => const SkeletonView(count: 1),
            AskPhase.form || AskPhase.sending => _Form(
              viewModel: viewModel,
              contact: _contact,
              busy: state.data == AskPhase.sending,
            ),
            AskPhase.failed => _Failed(viewModel: viewModel),
            _ => _Status(viewModel: viewModel, phase: state.data),
          },
        ),
      ],
    );
  }
}
