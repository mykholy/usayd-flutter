import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/base/dependency_injection.dart';
import '../../../core/blocs/generic_cubit/generic_cubit.dart';
import '../../../core/design_system/design_system.dart';
import '../../../shared/widgets/context_format.dart';
import '../domain/entities/learner_ref.dart';
import '../domain/entities/renewal_entities.dart';
import '../domain/repositories/renewal_repository.dart';
import 'plan_money.dart';
import 'view_models/price_change_view_model.dart';

/// UX-GLOB-007 · the renewal price change: old and new price, the date it
/// applies, the reason if the server sent one, and the three answers. When
/// [blocking] there is no way out except an answer (or “Change plan”, which
/// leaves the notice for this launch only: it returns while unanswered).
class PriceChangeView extends StatefulWidget {
  const PriceChangeView({
    super.key,
    required this.notice,
    required this.zone,
    required this.blocking,
    required this.onFinished,
    required this.learner,
    required this.canAccept,
    this.onChangePlan,
  });

  final PriceChange notice;
  final String zone;
  final LearnerRef? learner;

  /// Accepting is agreeing to pay: not offered for a child without consent.
  final bool canAccept;
  final bool blocking;

  /// Called once the notice is over: [answered] says whether the server
  /// recorded an answer.
  final void Function({required bool answered}) onFinished;
  final VoidCallback? onChangePlan;

  @override
  State<PriceChangeView> createState() => _PriceChangeViewState();
}

class _PriceChangeViewState extends State<PriceChangeView> {
  late final viewModel = PriceChangeViewModel(
    repository: sl<RenewalRepository>(),
    notice: widget.notice,
    learnerId: widget.learner?.id,
  );

  @override
  void dispose() {
    viewModel.dispose();
    super.dispose();
  }

  Future<void> _answer(PriceAnswer a) async {
    await viewModel.answer(a);
    if (viewModel.phase.state.data == PriceChangePhase.answered) {
      widget.onFinished(answered: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<
      GenericCubit<PriceChange>,
      GenericCubitState<PriceChange>
    >(
      bloc: viewModel.notice,
      builder: (context, noticeState) =>
          BlocBuilder<
            GenericCubit<PriceChangePhase>,
            GenericCubitState<PriceChangePhase>
          >(
            bloc: viewModel.phase,
            builder: (context, phase) {
              final n = noticeState.data;
              final busy = phase.data == PriceChangePhase.submitting;
              final changed = phase.data == PriceChangePhase.changed;
              final failed = phase.data == PriceChangePhase.failed;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: UsaydSpace.s12,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.priceChangeTitle,
                      style: context.type.title.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (changed)
                    InlineAlert(
                      tone: AlertTone.warn,
                      title: l10n.priceChangeChanged,
                    ),
                  if (failed)
                    InlineAlert(
                      tone: AlertTone.err,
                      title: l10n.priceChangeFailed,
                    ),
                  Text(
                    l10n.priceChangeFrom(n.oldPrice.text(context)),
                    style: context.type.body,
                  ),
                  Text(
                    l10n.priceChangeTo(
                      context.fmt.longDate(n.effectiveUtc, widget.zone),
                      n.newPrice.text(context),
                    ),
                    style: context.type.title.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (n.reason != null)
                    Text(
                      context.loc(n.reason!),
                      style: context.type.bodyS.copyWith(
                        color: context.tokens.tx2,
                      ),
                    ),
                  if (widget.blocking)
                    Text(
                      l10n.priceChangeMust,
                      style: context.type.bodyS.copyWith(
                        color: context.tokens.tx2,
                      ),
                    ),
                  if (changed)
                    UsaydButton(
                      label: l10n.commonConfirm,
                      expand: true,
                      onPressed: viewModel.acknowledgeChange,
                    )
                  else if (failed)
                    UsaydButton(
                      label: l10n.stateRetry,
                      expand: true,
                      onPressed: viewModel.retry,
                    )
                  else ...[
                    if (widget.canAccept)
                      UsaydButton(
                        key: const ValueKey('price-accept'),
                        label: l10n.priceChangeAccept,
                        expand: true,
                        loading: busy,
                        onPressed: busy
                            ? null
                            : () => unawaited(_answer(PriceAnswer.accept)),
                      ),
                    UsaydButton(
                      key: const ValueKey('price-turn-off'),
                      label: l10n.priceChangeTurnOff,
                      variant: UsaydButtonVariant.secondary,
                      expand: true,
                      onPressed: busy
                          ? null
                          : () => unawaited(_answer(PriceAnswer.turnOff)),
                    ),
                    if (n.canChangePlan && widget.onChangePlan != null)
                      UsaydButton(
                        key: const ValueKey('price-change-plan'),
                        label: l10n.priceChangePlan,
                        variant: UsaydButtonVariant.ghost,
                        expand: true,
                        onPressed: busy ? null : widget.onChangePlan,
                      ),
                  ],
                  if (!widget.blocking)
                    UsaydButton(
                      label: l10n.commonClose,
                      variant: UsaydButtonVariant.secondary,
                      expand: true,
                      onPressed: busy
                          ? null
                          : () => widget.onFinished(answered: false),
                    ),
                ],
              );
            },
          ),
    );
  }
}

/// A dismissible review of the notice from “My subscription”.
Future<void> showPriceChangeSheet(
  BuildContext context, {
  required PriceChange notice,
  required String zone,
  required Future<void> Function() onChanged,
  required LearnerRef? learner,
  required bool canAccept,
}) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: Colors.transparent,
  builder: (sheet) => ContentSheet(
    child: Flexible(
      child: SingleChildScrollView(
        child: PriceChangeView(
          notice: notice,
          zone: zone,
          blocking: false,
          learner: learner,
          canAccept: canAccept,
          onFinished: ({required answered}) {
            Navigator.of(sheet).pop();
            if (answered) unawaited(onChanged());
          },
        ),
      ),
    ),
  ),
);
