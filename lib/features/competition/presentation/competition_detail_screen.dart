import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/blocs/generic_cubit/generic_cubit_load.dart';
import '../../../core/common/idempotency_key.dart';
import '../../../core/common/models/failure.dart';
import '../../../core/design_system/design_system.dart';
import '../../../core/routing/app_route.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../../auth/presentation/child_account.dart';
import '../domain/entities/competition_detail.dart';
import '../domain/repositories/competition_detail_repository.dart';

/// UX-LEARNER-021 · /competitions/:id (USYD-762,
/// `competition_native_v1`). A child's registration goes through the
/// guardian (O-04).
class CompetitionDetailScreen extends StatefulWidget {
  const CompetitionDetailScreen({super.key, required this.competitionId});

  final String competitionId;

  @override
  State<CompetitionDetailScreen> createState() =>
      _CompetitionDetailScreenState();
}

class _CompetitionDetailScreenState extends State<CompetitionDetailScreen> {
  final CompetitionDetailRepository repository = sl();
  final GenericCubit<CompetitionDetail?> detail = GenericCubit(null);

  /// One key for this registration, so a retry never registers twice.
  final _key = newIdempotencyKey();
  bool sending = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    detail.close();
    super.dispose();
  }

  Future<void> _load() =>
      detail.load(() => repository.getDetail(widget.competitionId));

  Future<void> _register() async {
    if (sending) return;
    final toast = context.toast;
    final failed = context.l10n.compNotRegistered;
    setState(() => sending = true);
    try {
      final next = await repository.register(
        id: widget.competitionId,
        idempotencyKey: _key,
      );
      if (mounted) detail.onUpdateData(next);
    } on Failure {
      if (mounted) toast.error(failed);
    }
    if (mounted) setState(() => sending = false);
  }

  Widget _section(String title, List<String> lines) => UsaydCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s8,
      children: [
        Semantics(header: true, child: Text(title, style: context.type.title)),
        for (final line in lines) Text(line),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return UsaydMobileScaffold(
      screenId: 'UX-LEARNER-021',
      onRefresh: _load,
      header: NightHeader(
        title: l10n.compDetails,
        onBack: () =>
            context.canPop() ? context.pop() : context.go(AppRoute.competition),
      ),
      body: CubitStateView<CompetitionDetail>(
        cubit: detail,
        onRetry: () => unawaited(_load()),
        data: (d) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            const SampleDataTag(),
            Text(context.loc(d.title), style: context.type.h2),
            Text(context.loc(d.overview)),
            _section(l10n.compWhoCanJoin, [
              for (final e in d.eligibility) context.loc(e),
            ]),
            _section(l10n.compRules, [for (final r in d.rules) context.loc(r)]),
            _section(l10n.compSchedule, [
              for (final s in d.stages)
                '${context.loc(s.title)} · '
                    '${context.fmt.shortDate(s.startUtc, d.zoneId)} · '
                    '${context.fmt.time(s.startUtc, d.zoneId)}',
              context.cityFor(d.zoneId),
            ]),
            _section(l10n.compJudging, [context.loc(d.judging)]),
            if (d.registered)
              InlineAlert(tone: AlertTone.ok, title: l10n.compRegistered)
            else if (!d.registrationOpen)
              InlineAlert(title: l10n.compClosed)
            else if (context.isChildAccount)
              InlineAlert(title: l10n.compAskGuardian)
            else
              UsaydButton(
                label: l10n.compRegister,
                size: UsaydButtonSize.lg,
                expand: true,
                loading: sending,
                onPressed: sending ? null : () => unawaited(_register()),
              ),
          ],
        ),
      ),
    );
  }
}
