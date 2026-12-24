import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/context_format.dart';
import '../../auth/presentation/cubits/session_cubit.dart';
import '../domain/entities/guardian_entities.dart';
import 'purpose_label.dart';
import 'view_models/guardian_invitation_view_model.dart';

part 'items/invitation_decide.dart';
part 'items/invitation_intro.dart';
part 'items/invitation_otp.dart';
part 'items/invitation_outcome.dart';

/// UX-JR-02 · the guardian opens the link: who the child is and what they
/// would agree to, a one-time code, then their decision per purpose and a
/// signed declaration (USYD-488, 489; O-04). The token is a secret: it is a
/// path segment the router keeps out of route names, and this screen never
/// shows or logs it. A signed-out guardian signs in first and comes back.
class GuardianInvitationScreen extends StatefulWidget {
  const GuardianInvitationScreen({super.key, required this.token});

  final String token;

  @override
  State<GuardianInvitationScreen> createState() =>
      _GuardianInvitationScreenState();
}

class _GuardianInvitationScreenState extends State<GuardianInvitationScreen> {
  late final viewModel = sl<GuardianInvitationViewModel>(param1: widget.token);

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

  void _leave() => context.canPop() ? context.pop() : context.go(AppRoute.home);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-JR-02',
      header: NightHeader(title: l10n.guardianInvTitle, onBack: _leave),
      body:
          BlocBuilder<
            GenericCubit<InvitationPhase>,
            GenericCubitState<InvitationPhase>
          >(
            bloc: viewModel.phase,
            builder: (context, state) => switch (state.data) {
              InvitationPhase.loading => const SkeletonView(count: 2),
              InvitationPhase.intro => _Intro(viewModel: viewModel),
              InvitationPhase.otp => _Otp(viewModel: viewModel),
              InvitationPhase.decide || InvitationPhase.submitting => _Decide(
                viewModel: viewModel,
                busy: state.data == InvitationPhase.submitting,
              ),
              final p => _Outcome(
                viewModel: viewModel,
                phase: p,
                onDone: _leave,
              ),
            },
          ),
    );
  }
}
