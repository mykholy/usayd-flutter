import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../../auth/presentation/child_account.dart';
import '../../domain/entities/today_entities.dart';
import 'home_showcase.dart';

/// Compare and questions under the plans (USYD-761). Compare is one card per
/// fact, so it stays readable with large text. A child sees no prices.
class PlanCompare extends StatelessWidget {
  const PlanCompare({super.key, required this.plans, required this.questions});

  final List<PlanOffer> plans;
  final List<PlanQuestion> questions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final fmt = context.fmt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        _heading(context, l10n.plansCompare),
        _facts(context, l10n.plansLessonsPerMonth, [
          for (final p in plans) fmt.digits('${p.lessonsPerMonth}'),
        ]),
        _facts(context, l10n.plansMinutes, [
          for (final p in plans) fmt.digits('${p.minutesPerLesson}'),
        ]),
        if (!context.isChildAccount)
          _facts(context, l10n.plansPrice, [
            for (final p in plans) planPriceLabel(context, p.price),
          ]),
        if (questions.isNotEmpty) _heading(context, l10n.plansFaq),
        for (final q in questions)
          UsaydCard(
            child: Material(
              type: MaterialType.transparency,
              child: ExpansionTile(
                tilePadding: EdgeInsets.zero,
                shape: const Border(),
                title: Text(context.loc(q.question)),
                childrenPadding: const EdgeInsets.only(bottom: UsaydSpace.s8),
                expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
                children: [Text(context.loc(q.answer))],
              ),
            ),
          ),
      ],
    );
  }

  Widget _heading(BuildContext context, String text) => Semantics(
    header: true,
    child: Text(
      text,
      style: context.type.h3.copyWith(fontWeight: FontWeight.w800),
    ),
  );

  Widget _facts(BuildContext context, String title, List<String> values) =>
      UsaydCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s8,
          children: [
            Text(title, style: context.type.label),
            for (var i = 0; i < plans.length; i++)
              MergeSemantics(
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: UsaydSpace.s12,
                  children: [
                    Text(context.loc(plans[i].name)),
                    Text(
                      values[i],
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
          ],
        ),
      );
}
