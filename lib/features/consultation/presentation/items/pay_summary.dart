part of '../consultation_pay_screen.dart';

/// Teacher, length, both times, total and the hold deadline.
class _PaySummary extends StatelessWidget {
  const _PaySummary({required this.hold, required this.viewModel});

  final ConsultationHold hold;
  final ConsultationPayViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final fmt = context.fmt;
    final learnerZone = hold.learnerZoneId;
    final teacherZone = hold.teacher.zoneId;
    String when(String zone) =>
        '${fmt.shortDate(hold.startUtc, zone)} · ${fmt.time(hold.startUtc, zone)}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        const SampleDataTag(),
        BlocBuilder<GenericCubit<PayOutcome>, GenericCubitState<PayOutcome>>(
          bloc: viewModel.outcome,
          builder: (context, out) => switch (out.data) {
            PayOutcome.expired => InlineAlert(
              tone: AlertTone.warn,
              title: l10n.consultationExpiredTitle,
              body: l10n.consultationExpiredBody,
              action: UsaydButton(
                label: l10n.consultationChoose,
                variant: UsaydButtonVariant.secondary,
                onPressed: () => context.pop(),
              ),
            ),
            PayOutcome.failed => InlineAlert(
              tone: AlertTone.err,
              title: l10n.consultationPayFailedTitle,
              body: l10n.consultationPayFailedBody,
            ),
            _ => InlineAlert(
              tone: AlertTone.info,
              title: l10n.consultationHeldUntil(
                fmt.time(hold.expiresAtUtc, learnerZone),
              ),
            ),
          },
        ),
        UsaydCard(
          padding: const EdgeInsets.all(UsaydSpace.s16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s12,
            children: [
              _Row(l10n.consultationRowTeacher, hold.teacher.name),
              _Row(
                l10n.consultationRowLength,
                consultationLength(context, hold.minutes),
              ),
              _Row(l10n.consultationRowTime, when(learnerZone)),
              if (teacherZone != learnerZone)
                _Row(l10n.consultationRowTeacherTime, when(teacherZone)),
              if (hold.question != null)
                _Row(l10n.consultationQuestionLabel, hold.question!),
              Divider(color: c.line, height: 1),
              _Row(
                l10n.consultationRowTotal,
                consultationMoney(context, hold.price),
                strong: true,
              ),
            ],
          ),
        ),
        Text(
          '${l10n.consultationPayNote}\n${l10n.consultationStartsIn}',
          style: context.type.caption.copyWith(color: c.tx2),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value, {this.strong = false});

  final String label;
  final String value;
  final bool strong;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: UsaydSpace.s12,
    children: [
      Expanded(
        flex: 2,
        child: Text(
          label,
          style: context.type.bodyS.copyWith(color: context.tokens.tx2),
        ),
      ),
      Expanded(
        flex: 3,
        child: Text(
          value,
          textAlign: TextAlign.end,
          style: (strong ? context.type.title : context.type.label).copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    ],
  );
}
