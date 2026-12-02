import 'package:material_ui/material_ui.dart';

import '../../../constants/asset_paths.dart';
import '../../foundation/usayd_illustration.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';
import '../usayd_button/usayd_button.dart';

part 'items/mission_steps.dart';

/// Today's mission (`.k-mission`): lantern badge, eyebrow, title, step dots,
/// steps text and the primary action.
class MissionCard extends StatelessWidget {
  const MissionCard({
    super.key,
    required this.eyebrow,
    required this.title,
    required this.stepsText,
    required this.actionLabel,
    required this.onStart,
    this.stepCount = 3,
    this.currentStep = 1,
  });

  final String eyebrow;
  final String title;
  final String stepsText;
  final String actionLabel;
  final VoidCallback? onStart;
  final int stepCount;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [c.okBg, Color.lerp(c.okBg, c.bgRaised, 0.4)!],
        ),
        border: Border.all(color: c.ok.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          Row(
            spacing: UsaydSpace.s12,
            children: [
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(UsaydSpace.s4),
                decoration: BoxDecoration(
                  color: c.bgRaised,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: UsaydPalette.kidsInk, width: 2),
                ),
                child: const UsaydIllustration(UsaydAssets.kidsLanternGold),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(eyebrow, style: t.caption.copyWith(color: c.tx2)),
                    Semantics(header: true, child: Text(title, style: t.h3)),
                  ],
                ),
              ),
            ],
          ),
          _MissionSteps(count: stepCount, current: currentStep),
          Text(stepsText, style: t.bodyS.copyWith(color: c.tx2)),
          UsaydButton(
            label: actionLabel,
            onPressed: onStart,
            variant: UsaydButtonVariant.accent,
            size: UsaydButtonSize.lg,
            expand: true,
          ),
        ],
      ),
    );
  }
}
