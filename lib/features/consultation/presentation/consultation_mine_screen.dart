import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/consultation_entities.dart';
import 'consultation_cancel_sheet.dart';
import 'consultation_format.dart';
import 'view_models/consultation_mine_view_model.dart';

part 'items/consultation_tile.dart';

/// UX-MOBILE-019 · /consultation/mine: the learner's consultations with the
/// teacher, the time in the learner's zone, the length and the status.
class ConsultationMineScreen extends StatefulWidget {
  const ConsultationMineScreen({super.key});

  @override
  State<ConsultationMineScreen> createState() => _ConsultationMineScreenState();
}

class _ConsultationMineScreenState extends State<ConsultationMineScreen> {
  final viewModel = ConsultationMineViewModel(repository: sl());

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

  Future<void> _confirmCancel(String id) async {
    final yes = await showCancelConsultationSheet(context);
    if (yes != true || !mounted) return;
    final done = await viewModel.cancel(id);
    if (done == false && mounted) {
      context.toast.error(context.l10n.consultationCancelFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-019-MINE',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.consultationMineTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.home),
      ),
      body: CubitStateView<List<Consultation>>(
        cubit: viewModel.items,
        onRetry: viewModel.load,
        isEmpty: (v) => v.isEmpty,
        emptyActionLabel: l10n.consultationBook,
        onEmptyAction: () => context.push(AppRoute.consultation),
        data: (items) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            const SampleDataTag(),
            for (final (title, group) in [
              (
                l10n.consultationUpcoming,
                items.where((c) => c.status.isUpcoming),
              ),
              (l10n.consultationPast, items.where((c) => !c.status.isUpcoming)),
            ])
              if (group.isNotEmpty) ...[
                Semantics(
                  header: true,
                  child: Text(title, style: context.type.label),
                ),
                for (final c in group)
                  BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
                    bloc: viewModel.cancelling,
                    builder: (context, busy) => _ConsultationTile(
                      consultation: c,
                      busy: busy.data,
                      onCancel: c.canCancel ? () => _confirmCancel(c.id) : null,
                    ),
                  ),
              ],
          ],
        ),
      ),
    );
  }
}
