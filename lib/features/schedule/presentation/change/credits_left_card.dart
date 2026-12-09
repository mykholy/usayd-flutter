import 'dart:async';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/base/dependency_injection.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/routing/app_route.dart';
import '../../../../shared/screen_state/cubit_state_view.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../domain/entities/lesson_change_entities.dart';
import '../../domain/repositories/lesson_change_repository.dart';
import '../view_models/credits_left_view_model.dart';

/// Credits left for an extra lesson (USYD-781), under the agenda. Booking
/// itself is the Schedule's Book button; with credits there is no payment
/// step. With none, the renewal date and what the server allows. The credit
/// count never shows in Kids (it has no Schedule route).
class CreditsLeftCard extends StatefulWidget {
  const CreditsLeftCard({
    super.key,
    required this.zoneId,
    required this.refreshOn,
  });

  final String zoneId;

  /// Reloaded whenever this changes (the Schedule was refreshed).
  final Object refreshOn;

  @override
  State<CreditsLeftCard> createState() => _CreditsLeftCardState();
}

class _CreditsLeftCardState extends State<CreditsLeftCard> {
  final viewModel = CreditsLeftViewModel(
    repository: sl<LessonChangeRepository>(),
  );

  @override
  void initState() {
    super.initState();
    unawaited(viewModel.load());
  }

  @override
  void didUpdateWidget(CreditsLeftCard old) {
    super.didUpdateWidget(old);
    if (!identical(old.refreshOn, widget.refreshOn)) {
      unawaited(viewModel.load());
    }
  }

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CubitStateView<CreditsLeft>(
    cubit: viewModel.credits,
    skeleton: SkeletonLayout.rows,
    skeletonCount: 1,
    onRetry: viewModel.load,
    data: (c) => _Card(credits: c, zoneId: widget.zoneId),
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.credits, required this.zoneId});

  final CreditsLeft credits;
  final String zoneId;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final none = credits.available <= 0;
    final renewal = credits.nextRenewalUtc;
    return UsaydCard(
      key: const ValueKey('credits-left'),
      title: l10n.creditsLeftTitle,
      icon: UsaydIcons.ticket,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          Text(
            none
                ? l10n.creditsLeftNone
                : l10n.creditsLeftCount(fmt.count(credits.available)),
            style: context.type.title.copyWith(fontWeight: FontWeight.w800),
          ),
          if (renewal != null)
            Text(
              l10n.creditsLeftRenews(fmt.longDate(renewal, zoneId)),
              style: context.type.bodyS.copyWith(color: context.tokens.tx2),
            ),
          if (none && credits.canChangePlan)
            UsaydButton(
              label: l10n.creditsLeftChange,
              variant: UsaydButtonVariant.secondary,
              expand: true,
              onPressed: () =>
                  unawaited(context.push(AppRoute.web(WebDestination.support))),
            ),
        ],
      ),
    );
  }
}
