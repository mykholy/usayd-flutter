import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/revision_entities.dart';
import 'view_models/revision_view_model.dart';

/// UX-LEARNER-014 · /revision (USYD-762, `revision_v1`). The ayahs are the
/// reader placeholder until a licensed source is approved (O-06).
class RevisionScreen extends StatefulWidget {
  const RevisionScreen({super.key});

  @override
  State<RevisionScreen> createState() => _RevisionScreenState();
}

class _RevisionScreenState extends State<RevisionScreen> {
  final viewModel = RevisionViewModel(repository: sl());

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
      screenId: 'UX-LEARNER-014',
      onRefresh: viewModel.load,
      header: NightHeader(
        title: l10n.revisionTitle,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.splash),
      ),
      body: CubitStateView<List<RevisionTask>>(
        cubit: viewModel.tasks,
        onRetry: viewModel.load,
        isEmpty: (tasks) => tasks.isEmpty,
        data: (tasks) =>
            BlocBuilder<
              GenericCubit<RevisionState>,
              GenericCubitState<RevisionState>
            >(
              bloc: viewModel.state,
              builder: (context, state) {
                final task = viewModel.current;
                return task == null
                    ? _summary(context, tasks, state.data)
                    : _task(context, tasks, task, state.data);
              },
            ),
      ),
    );
  }

  String _range(BuildContext context, RevisionTask t) =>
      context.fmt.digits(context.l10n.revisionRange(t.fromAyah, t.toAyah));

  Widget _task(
    BuildContext context,
    List<RevisionTask> tasks,
    RevisionTask task,
    RevisionState state,
  ) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s14,
      children: [
        const SampleDataTag(),
        Text(
          context.fmt.digits(
            l10n.revisionProgress(state.done.length + 1, tasks.length),
          ),
        ),
        Semantics(
          header: true,
          child: Text(context.loc(task.surah), style: context.type.h2),
        ),
        Text(
          '${_range(context, task)} · ${l10n.revisionWhy(task.reason.name)}',
        ),
        Text(context.fmt.digits(l10n.revisionMinutes(task.minutes))),
        QuranReaderPlaceholder(
          surahName: context.loc(task.surah),
          ayahNumbers: [
            for (
              var a = task.fromAyah;
              a <= task.toAyah && a < task.fromAyah + 5;
              a++
            )
              a,
          ],
        ),
        Text(l10n.revisionHowDidItGo, style: context.type.h3),
        for (final r in SelfCheck.values)
          UsaydButton(
            key: ValueKey('rate-${r.name}'),
            label: l10n.revisionRating(r.name),
            icon: state.rating == r ? UsaydIcons.badgeCheck : null,
            variant: state.rating == r
                ? UsaydButtonVariant.accent
                : UsaydButtonVariant.secondary,
            expand: true,
            onPressed: () => viewModel.rate(r),
          ),
        if (state.failed)
          InlineAlert(tone: AlertTone.err, title: l10n.revisionNotSaved),
        UsaydButton(
          label: l10n.revisionDone,
          size: UsaydButtonSize.lg,
          expand: true,
          loading: state.saving,
          onPressed: state.rating == null || state.saving
              ? null
              : () => unawaited(viewModel.finish()),
        ),
      ],
    );
  }

  Widget _summary(
    BuildContext context,
    List<RevisionTask> tasks,
    RevisionState state,
  ) {
    final l10n = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        InlineAlert(
          tone: AlertTone.ok,
          title: l10n.revisionAllDone,
          body: l10n.revisionMapNote,
        ),
        for (final t in tasks)
          UsaydCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.loc(t.surah), style: context.type.title),
                Text(_range(context, t)),
                Text(l10n.revisionRating(state.done[t.id]!.name)),
              ],
            ),
          ),
        UsaydButton(
          label: l10n.revisionToMap,
          expand: true,
          onPressed: () => context.go(AppRoute.memory),
        ),
      ],
    );
  }
}
