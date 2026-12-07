part of '../today_screen.dart';

/// Home hero: a handwritten greeting over a two-tone headline, today's
/// progress chips, then the next-lesson card and slide-to-join.
class _TodayHero extends StatelessWidget {
  const _TodayHero({required this.viewModel});

  final TodayViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    return BlocBuilder<GenericCubit<TodayView?>, GenericCubitState<TodayView?>>(
      bloc: viewModel.today,
      builder: (context, state) {
        final view = state.data;
        final loading =
            state is GenericLoadingState || state is GenericInitialState;
        if (view == null && loading) return const _TodayHeroSkeleton();
        final lesson = view?.nextLesson;
        final progress = view?.startHere?.progress;
        final due = view?.summary.dueRevisions ?? 0;
        final headline = context.type.h1.copyWith(
          color: context.surfaceTx,
          fontSize: 30,
          height: 1.4,
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s16,
          children: [
            // One heading for screen readers: greeting + headline.
            MergeSemantics(
              child: Semantics(
                header: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.todayGreeting(firstName(view?.learnerName ?? '')),
                      style: context.type.hand.copyWith(
                        color: context.onNight ? c.lamp : c.txAccent,
                        fontSize: 22,
                      ),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '${l10n.homeHeadlineLead}\n'),
                          TextSpan(
                            text: l10n.homeHeadlineTail,
                            style: TextStyle(
                              color: context.onNight ? c.lamp : c.txAccent,
                            ),
                          ),
                        ],
                      ),
                      style: headline,
                    ),
                  ],
                ),
              ),
            ),
            if (progress != null || due > 0)
              Wrap(
                spacing: UsaydSpace.s8,
                runSpacing: UsaydSpace.s8,
                children: [
                  if (progress != null) _WirdChip(progress: progress),
                  if (due > 0)
                    _HeroChip(
                      leading: UsaydIcon(
                        UsaydIcons.refreshCw,
                        size: UsaydSize.iconS,
                        color: context.surfaceTx,
                      ),
                      label: l10n.homeDueRevisions(due, context.fmt.count(due)),
                    ),
                ],
              ),
            if (lesson != null)
              _NextLessonGlassCard(lesson: lesson, viewModel: viewModel),
          ],
        );
      },
    );
  }
}

/// “40% of today's wird done” with a small ring.
class _WirdChip extends StatelessWidget {
  const _WirdChip({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final pct = context.fmt.count((progress.clamp(0, 1) * 100).round());
    return _HeroChip(
      leading: SizedBox.square(
        dimension: 18,
        child: CircularProgressIndicator(
          value: progress.clamp(0, 1).toDouble(),
          strokeWidth: 3,
          strokeCap: StrokeCap.round,
          color: context.onNight ? c.lamp : c.ok,
          backgroundColor: context.onNight
              ? c.txOnBrand.withValues(alpha: 0.18)
              : c.bgSunken,
        ),
      ),
      label: context.l10n.homeWirdDone(pct),
    );
  }
}

/// White pill on paper (glass on night) with a leading mark.
class _HeroChip extends StatelessWidget {
  const _HeroChip({required this.leading, required this.label});

  final Widget leading;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final night = context.onNight;
    return Container(
      padding: const EdgeInsetsDirectional.fromSTEB(
        UsaydSpace.s10,
        UsaydSpace.s6,
        UsaydSpace.s14,
        UsaydSpace.s6,
      ),
      decoration: BoxDecoration(
        color: night ? UsaydPalette.glassFill : c.bgRaised,
        borderRadius: BorderRadius.circular(UsaydRadius.full),
        border: Border.all(
          color: night ? UsaydPalette.glassBorderSoft : c.line,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: UsaydSpace.s8,
        children: [
          ExcludeSemantics(child: leading),
          Flexible(
            child: Text(
              label,
              style: context.type.labelS.copyWith(color: context.surfaceTx),
            ),
          ),
        ],
      ),
    );
  }
}
