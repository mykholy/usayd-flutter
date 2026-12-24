import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../domain/entities/guardian_entities.dart';
import 'purpose_label.dart';
import 'view_models/guardian_family_view_model.dart';

part 'items/family_list.dart';
part 'items/family_withdraw.dart';

/// USYD-783 · the guardian's children, what they agreed to for each, and
/// withdrawing a consent (USYD-343). Withdrawal is explained before anything
/// happens, in place of the list.
class GuardianFamilyScreen extends StatefulWidget {
  const GuardianFamilyScreen({super.key});

  @override
  State<GuardianFamilyScreen> createState() => _GuardianFamilyScreenState();
}

class _GuardianFamilyScreenState extends State<GuardianFamilyScreen> {
  late final viewModel = sl<GuardianFamilyViewModel>();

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

  /// Back closes the withdrawal panel first; while it is being sent it stays.
  void _back() {
    switch (viewModel.withdrawStep.state.data) {
      case WithdrawStep.none:
        context.canPop() ? context.pop() : context.go(AppRoute.home);
      case WithdrawStep.explain || WithdrawStep.working:
        viewModel.cancelWithdraw();
      case WithdrawStep.done || WithdrawStep.failed:
        viewModel.closeWithdraw();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      GenericCubit<WithdrawStep>,
      GenericCubitState<WithdrawStep>
    >(
      bloc: viewModel.withdrawStep,
      builder: (context, step) => PopScope(
        canPop: step.data == WithdrawStep.none,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: UsaydMobileScaffold(
          screenId: 'UX-JR-02-FAMILY',
          header: NightHeader(title: l10n.familyTitle, onBack: _back),
          body: step.data == WithdrawStep.none
              ? _FamilyList(viewModel: viewModel)
              : _Withdraw(viewModel: viewModel, step: step.data),
        ),
      ),
    );
  }
}
