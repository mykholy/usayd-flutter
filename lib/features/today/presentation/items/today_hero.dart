part of '../today_screen.dart';

/// Night hero (`.u-mhero` v2): wird progress ring beside the greeting, the
/// next-lesson glass card and slide-to-join.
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
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s14,
          children: [
            Row(
              spacing: UsaydSpace.s14,
              children: [
                if (progress != null) _WirdRing(progress: progress),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: UsaydSpace.s4,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.todayGreeting(
                            firstName(view?.learnerName ?? ''),
                          ),
                          style: context.type.h2.copyWith(
                            color: c.txOnBrand,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        l10n.todaySubtitle,
                        style: context.type.bodyS.copyWith(color: c.txOnBrand2),
                      ),
                    ],
                  ),
                ),
                if (progress == null)
                  const UsaydIllustration(UsaydAssets.lanternsNight, width: 96),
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

/// “40% of today’s wird done” ring with the percentage in the centre.
class _WirdRing extends StatelessWidget {
  const _WirdRing({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final pct = context.fmt.count((progress.clamp(0, 1) * 100).round());
    return ProgressRing(
      value: progress,
      label: l10n.homeWirdDone(pct),
      child: Text(
        l10n.homePercent(pct),
        textScaler: TextScaler.noScaling,
        style: context.type.title.copyWith(color: context.tokens.txOnBrand),
      ),
    );
  }
}
