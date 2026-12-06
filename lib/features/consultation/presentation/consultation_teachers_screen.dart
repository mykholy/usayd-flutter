import 'dart:async';
import 'dart:math' as math;

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/constants/asset_paths.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../../shared/widgets/header_actions.dart';
import '../../today/presentation/widgets/home_showcase.dart';
import '../domain/entities/consultation_entities.dart';
import 'view_models/consultation_teachers_view_model.dart';

part 'items/consultation_money.dart';
part 'items/consultation_teacher_card.dart';

/// UX-MOBILE-019 · /consultation: pick the teacher for a fiqh consultation.
/// Same night header as Today; the next steps (length, day and hour, pay)
/// follow once a teacher is chosen.
class ConsultationTeachersScreen extends StatefulWidget {
  const ConsultationTeachersScreen({super.key});

  @override
  State<ConsultationTeachersScreen> createState() =>
      _ConsultationTeachersScreenState();
}

class _ConsultationTeachersScreenState
    extends State<ConsultationTeachersScreen> {
  final viewModel = sl<ConsultationTeachersViewModel>();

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
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-019',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.consultationTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.home),
        actions: [
          HeaderActions(
            icon: UsaydIcons.lifeBuoy,
            label: l10n.commonHelpSupport,
            route: AppRoute.web(WebDestination.support),
          ),
        ],
        hero: Text(
          l10n.consultationTeachersNote,
          style: context.type.body.copyWith(color: context.surfaceTx2),
        ),
        photo: const AssetImage(UsaydAssets.photoAzharCourtyard),
        photoAlignment: const Alignment(0, -0.35),
      ),
      body: CubitStateView<ConsultationCatalog>(
        cubit: viewModel.catalog,
        onRetry: viewModel.load,
        isEmpty: (v) => v.teachers.isEmpty,
        data: (catalog) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            const SampleDataTag(),
            for (var i = 0; i < catalog.teachers.length; i++)
              ScrollReveal(
                index: i,
                builder: (context, _) => _ConsultationTeacherCard(
                  teacher: catalog.teachers[i],
                  zoneId: catalog.learnerZoneId,
                  onChoose: () => context.push(
                    AppRoute.consultationBook(catalog.teachers[i].id),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
