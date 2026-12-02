part of '../today_screen.dart';

/// Professional home: shortcuts → start here → wird → suggestion → plans →
/// featured teachers. Learning first; catalogue sections follow.
class _TodayBody extends StatelessWidget {
  const _TodayBody({required this.view, required this.viewModel});

  final TodayView view;
  final TodayViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    final start = view.startHere;
    final suggestion = view.suggestion;
    var i = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s24,
      children: [
        const SampleDataTag(),
        RiseIn(index: i++, child: const _ShortcutsGrid()),
        if (start != null)
          RiseIn(
            index: i++,
            child: _StartHereCard(task: start),
          ),
        if (view.wird.isNotEmpty)
          RiseIn(
            index: i++,
            child: _WirdList(items: view.wird),
          ),
        if (suggestion != null)
          RiseIn(
            index: i++,
            child: _SuggestionSection(
              suggestion: suggestion,
              viewModel: viewModel,
            ),
          ),
        if (view.plans.isNotEmpty)
          RiseIn(
            index: i++,
            child: _PlansSection(plans: view.plans),
          ),
        if (view.featuredTeachers.isNotEmpty)
          RiseIn(
            index: i++,
            child: _TeachersSection(teachers: view.featuredTeachers),
          ),
      ],
    );
  }
}
