import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/consultation_entities.dart';
import 'consultation_format.dart';
import 'view_models/consultation_mine_view_model.dart';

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
            for (final c in items) _ConsultationTile(consultation: c),
          ],
        ),
      ),
    );
  }
}

class _ConsultationTile extends StatelessWidget {
  const _ConsultationTile({required this.consultation});

  final Consultation consultation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final fmt = context.fmt;
    final zone = consultation.learnerZoneId;
    final (label, tone) = switch (consultation.status) {
      ConsultationStatus.awaitingTeacher => (
        l10n.consultationStatusAwaiting,
        ChipTone.warn,
      ),
      ConsultationStatus.confirmed => (
        l10n.consultationStatusConfirmed,
        ChipTone.ok,
      ),
      ConsultationStatus.completed => (
        l10n.consultationStatusCompleted,
        ChipTone.neutral,
      ),
      ConsultationStatus.cancelled => (
        l10n.consultationStatusCancelled,
        ChipTone.err,
      ),
    };
    return UsaydCard(
      padding: const EdgeInsets.all(UsaydSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s6,
        children: [
          Text(
            consultation.teacherName,
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          StatusChip(label: label, tone: tone),
          Text(
            '${fmt.longDate(consultation.startUtc, zone)} · '
            '${fmt.time(consultation.startUtc, zone)}',
            style: context.type.label,
          ),
          Text(
            '${consultationLength(context, consultation.minutes)} · '
            '${consultationMoney(context, consultation.price)}',
            style: context.type.bodyS.copyWith(color: c.tx2),
          ),
          if (consultation.question != null)
            Text(
              consultation.question!,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: context.type.bodyS.copyWith(color: c.tx2),
            ),
        ],
      ),
    );
  }
}
