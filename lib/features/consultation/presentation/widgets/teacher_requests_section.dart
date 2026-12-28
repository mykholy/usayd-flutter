import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../domain/entities/consultation_entities.dart';
import '../../domain/entities/consultation_request.dart';
import '../consultation_format.dart';
import '../view_models/teacher_consultations_view_model.dart';
import 'decline_consultation_sheet.dart';

/// “Consultation requests” on the teacher's day: the in-app notice of a paid
/// booking. Nothing is drawn when there is none; push belongs to the backend.
class TeacherRequestsSection extends StatelessWidget {
  const TeacherRequestsSection({super.key, required this.viewModel});

  final TeacherConsultationsViewModel viewModel;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<
        GenericCubit<List<ConsultationRequest>?>,
        GenericCubitState<List<ConsultationRequest>?>
      >(
        bloc: viewModel.items,
        builder: (context, state) {
          final items = state.data ?? const <ConsultationRequest>[];
          final failed = state is GenericErrorState<List<ConsultationRequest>?>;
          if (items.isEmpty && !failed) return const SizedBox.shrink();
          return Padding(
            padding: const EdgeInsets.only(bottom: UsaydSpace.s16),
            child: Column(
              key: const ValueKey('teacher-requests'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s12,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    context.l10n.consultationRequestsTitle,
                    style: context.type.title,
                  ),
                ),
                if (failed)
                  UsaydButton(
                    key: const ValueKey('teacher-requests-retry'),
                    label: context.l10n.stateRetry,
                    variant: UsaydButtonVariant.secondary,
                    onPressed: viewModel.load,
                  ),
                for (final r in items)
                  BlocBuilder<GenericCubit<bool>, GenericCubitState<bool>>(
                    bloc: viewModel.deciding,
                    builder: (context, busy) => _RequestCard(
                      request: r,
                      viewModel: viewModel,
                      busy: busy.data,
                    ),
                  ),
              ],
            ),
          );
        },
      );
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.viewModel,
    required this.busy,
  });

  final ConsultationRequest request;
  final TeacherConsultationsViewModel viewModel;

  /// An answer is in flight.
  final bool busy;

  Future<void> _decide(BuildContext context, {required bool accept}) async {
    if (!accept && await showDeclineConsultationSheet(context) != true) return;
    final done = await viewModel.decide(request.id, accept: accept);
    if (done == false && context.mounted) {
      context.toast.error(context.l10n.consultationDecisionFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final zone = request.teacherZoneId;
    final muted = context.type.bodyS.copyWith(color: context.tokens.tx2);
    final question = request.question;
    final when =
        '${fmt.longDate(request.startUtc, zone)} · '
        '${fmt.time(request.startUtc, zone)}';
    // Two requests must not both read “Accept”.
    final who = '${request.learnerFirstName}, $when';
    return UsaydCard(
      padding: const EdgeInsets.all(UsaydSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          Text(
            l10n.consultationRequestFrom(request.learnerFirstName),
            style: context.type.label,
          ),
          Text(
            '$when · ${consultationLength(context, request.minutes)}',
            style: context.type.body,
          ),
          if (question != null) Text(question, style: muted),
          if (request.status == ConsultationStatus.confirmed)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: StatusChip(
                label: l10n.consultationStatusConfirmed,
                tone: ChipTone.ok,
              ),
            ),
          if (request.needsDecision) ...[
            UsaydButton(
              key: ValueKey('consultation-accept-${request.id}'),
              label: l10n.consultationAccept,
              semanticLabel: '${l10n.consultationAccept}: $who',
              expand: true,
              onPressed: busy ? null : () => _decide(context, accept: true),
            ),
            UsaydButton(
              key: ValueKey('consultation-decline-${request.id}'),
              label: l10n.consultationDecline,
              semanticLabel: '${l10n.consultationDecline}: $who',
              variant: UsaydButtonVariant.secondary,
              expand: true,
              onPressed: busy ? null : () => _decide(context, accept: false),
            ),
          ],
        ],
      ),
    );
  }
}
