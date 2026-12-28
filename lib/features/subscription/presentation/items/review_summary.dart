part of '../checkout_review_screen.dart';

/// The kept times with a live countdown, the plan, and every date.
class _Held extends StatelessWidget {
  const _Held({required this.viewModel, required this.draft});

  final CheckoutReviewViewModel viewModel;
  final SubscribeDraft draft;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final c = context.tokens;
    final fmt = context.fmt;
    final zone = draft.learnerZoneId ?? 'Asia/Riyadh';
    final left = viewModel.remaining() ?? Duration.zero;
    final mm = (left.inMinutes).toString().padLeft(2, '0');
    final ss = (left.inSeconds % 60).toString().padLeft(2, '0');
    final lessons = draft.lessons;
    final selection = draft.selection;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        const SampleDataTag(),
        Semantics(
          liveRegion: false,
          child: Container(
            key: const ValueKey('review-countdown'),
            padding: const EdgeInsets.all(UsaydSpace.s12),
            decoration: BoxDecoration(
              color: left <= CheckoutReviewViewModel.warnAt
                  ? c.warnBg
                  : c.infoBg,
              borderRadius: BorderRadius.circular(UsaydRadius.md),
            ),
            child: Row(
              spacing: UsaydSpace.s8,
              children: [
                const UsaydIcon(UsaydIcons.timer),
                Expanded(
                  child: Text(
                    l10n.reviewHoldLeft(fmt.digits('$mm:$ss')),
                    style: context.type.label,
                  ),
                ),
              ],
            ),
          ),
        ),
        UsaydCard(
          title: l10n.reviewSummaryTitle,
          icon: UsaydIcons.calendarClock,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s6,
            children: [
              if (selection != null)
                Text(
                  [
                    ?selection.planName?.of(
                      Localizations.localeOf(context).languageCode,
                    ),
                    selection.term.label(context),
                  ].join(' · '),
                  key: const ValueKey('review-plan'),
                  style: context.type.label,
                ),
              if (draft.forChild.state.data case final child?)
                Text(
                  l10n.switcherFor(child.name),
                  key: const ValueKey('review-for-child'),
                ),
              if (draft.teacherName case final name?)
                Text(l10n.reviewTeacher(name)),
              if (lessons.isNotEmpty)
                Text(
                  l10n.reviewFirstLesson(
                    '${fmt.shortDate(lessons.first.startUtc, zone)} · '
                    '${fmt.time(lessons.first.startUtc, zone)}',
                  ),
                ),
            ],
          ),
        ),
        UsaydCard(
          title: l10n.reviewDatesTitle(fmt.count(lessons.length)),
          icon: UsaydIcons.calendarDays,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s6,
            children: [
              for (final l in lessons)
                Text(
                  '${fmt.shortDate(l.startUtc, zone)} · '
                  '${fmt.time(l.startUtc, zone)}',
                  style: context.type.body,
                ),
            ],
          ),
        ),
        _Quote(viewModel: viewModel),
      ],
    );
  }
}
