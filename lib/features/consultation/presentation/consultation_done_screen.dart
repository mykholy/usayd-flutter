import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/consultation_entities.dart';
import 'consultation_format.dart';

/// UX-MOBILE-019 · /consultation/done: the booking went through and the
/// teacher has been told. Shown in place of the pay screen.
class ConsultationDoneScreen extends StatelessWidget {
  const ConsultationDoneScreen({super.key, required this.consultation});

  final Consultation? consultation;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final fmt = context.fmt;
    final booked = consultation;
    return UsaydMobileScaffold(
      screenId: 'UX-MOBILE-019-DONE',
      header: NightHeader(
        title: l10n.consultationDoneTitle,
        onBack: () => context.go(AppRoute.home),
      ),
      body: booked == null
          ? StatePanel(
              kind: StatePanelKind.error,
              title: l10n.stateErrorTitle,
              body: l10n.stateErrorBody('CONSULTATION_NOT_FOUND'),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s16,
              children: [
                InlineAlert(
                  tone: AlertTone.ok,
                  title: l10n.consultationDoneTitle,
                  body: l10n.consultationDoneBody,
                ),
                UsaydCard(
                  padding: const EdgeInsets.all(UsaydSpace.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: UsaydSpace.s6,
                    children: [
                      Text(
                        booked.teacherName,
                        style: context.type.title.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        '${fmt.longDate(booked.startUtc, booked.learnerZoneId)} · '
                        '${fmt.time(booked.startUtc, booked.learnerZoneId)}',
                        style: context.type.label,
                      ),
                      Text(
                        '${consultationLength(context, booked.minutes)} · '
                        '${consultationMoney(context, booked.price)}',
                        style: context.type.bodyS.copyWith(color: c.tx2),
                      ),
                    ],
                  ),
                ),
                Text(
                  l10n.consultationStartsIn,
                  style: context.type.caption.copyWith(color: c.tx2),
                ),
              ],
            ),
      stickyCta: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          UsaydButton(
            label: l10n.consultationMineTitle,
            size: UsaydButtonSize.lg,
            expand: true,
            onPressed: () => context.go(AppRoute.consultationMine),
          ),
          UsaydButton(
            label: l10n.consultationDoneHome,
            variant: UsaydButtonVariant.secondary,
            expand: true,
            onPressed: () => context.go(AppRoute.home),
          ),
        ],
      ),
    );
  }
}
