import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/design_system/design_system.dart';
import '../../../shared/screen_state/cubit_state_view.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/learner_ref.dart';
import '../domain/entities/renewal_entities.dart';
import 'plan_money.dart';
import 'view_models/renew_now_view_model.dart';

/// Opens “Renew now” / “Pay now” (USYD-780): the server's new quote for a
/// renewal the learner has to complete. Paying is the pay step (USYD-777),
/// which is not built yet, so the pay button stays off and says so.
Future<void> showRenewNowSheet(
  BuildContext context, {
  required String zone,
  required LearnerRef? learner,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (_) => RenewNowSheet(zone: zone, learner: learner),
);

class RenewNowSheet extends StatefulWidget {
  const RenewNowSheet({super.key, required this.zone, required this.learner});

  final LearnerRef? learner;

  final String zone;

  @override
  State<RenewNowSheet> createState() => _RenewNowSheetState();
}

class _RenewNowSheetState extends State<RenewNowSheet> {
  late final viewModel = sl<RenewNowViewModel>(param1: widget.learner?.id);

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
    return ContentSheet(
      child: Flexible(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s12,
            children: [
              Text(l10n.renewNowTitle, style: context.type.h3),
              CubitStateView<RenewalQuote>(
                cubit: viewModel.quote,
                onRetry: () => unawaited(viewModel.load()),
                writeScreen: true,
                data: (quote) => _Quote(quote: quote, zone: widget.zone),
              ),
              UsaydButton(
                label: l10n.commonClose,
                variant: UsaydButtonVariant.ghost,
                expand: true,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Quote extends StatelessWidget {
  const _Quote({required this.quote, required this.zone});

  final RenewalQuote quote;
  final String zone;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    final until = quote.validUntilUtc;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s8,
      children: [
        Text(
          l10n.renewNowTotal(quote.total.text(context)),
          key: const ValueKey('renew-now-total'),
          style: context.type.title.copyWith(fontWeight: FontWeight.w800),
        ),
        Text(
          l10n.renewNowValid(
            '${fmt.longDate(until, zone)} ${fmt.time(until, zone)}',
          ),
          style: context.type.bodyS.copyWith(color: context.tokens.tx2),
        ),
        UsaydButton(
          key: const ValueKey('renew-now-pay'),
          label: l10n.billingPayNow,
          expand: true,
          onPressed: null,
          disabledReason: l10n.renewNowLater,
        ),
      ],
    );
  }
}
