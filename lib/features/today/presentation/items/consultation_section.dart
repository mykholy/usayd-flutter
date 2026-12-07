part of '../today_screen.dart';

/// Fiqh consultation (USYD-795): three short steps and a button that opens
/// the teacher list. Shown only with the `fiqh_consultation_v1` flag.
class _ConsultationSection extends StatelessWidget {
  const _ConsultationSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final steps = [
      (UsaydIcons.userRound, l10n.consultationStep1),
      (UsaydIcons.calendarClock, l10n.consultationStep2),
      (UsaydIcons.bellRing, l10n.consultationStep3),
    ];
    return HomeSection(
      kicker: l10n.consultationKicker,
      title: l10n.consultationTitle,
      note: l10n.consultationNote,
      child: Container(
        padding: const EdgeInsets.all(UsaydSpace.s16),
        decoration: BoxDecoration(
          color: c.okBg,
          borderRadius: BorderRadius.circular(UsaydRadius.lg),
          border: Border.all(color: c.line),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(UsaydRadius.lg),
          child: CustomPaint(
            painter: DoodlePatternPainter(
              color: c.tx.withValues(alpha: 0.06),
              textDirection: Directionality.of(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: UsaydSpace.s14,
              children: [
                for (var i = 0; i < steps.length; i++)
                  Row(
                    spacing: UsaydSpace.s12,
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: c.bgRaised,
                            shape: BoxShape.circle,
                            border: Border.all(color: c.line),
                          ),
                          child: Icon(
                            steps[i].$1,
                            size: UsaydSize.iconM,
                            color: c.tx,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Text(
                          '${context.fmt.count(i + 1)}. ${steps[i].$2}',
                          style: context.type.label.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                UsaydButton(
                  label: l10n.consultationBook,
                  trailingIcon: UsaydIcons.arrowRight,
                  expand: true,
                  onPressed: () => context.push(AppRoute.consultation),
                ),
                Align(
                  child: UsaydLink(
                    label: l10n.consultationMineTitle,
                    onPressed: () => context.push(AppRoute.consultationMine),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
