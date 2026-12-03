import 'package:material_ui/material_ui.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

part 'items/initials_avatar.dart';

/// Overlapping 40 px initials with a surface ring plus “+N” (`.u-avs`).
/// Initials only — no photos without written rights.
class AvatarStack extends StatelessWidget {
  const AvatarStack({
    super.key,
    required this.initials,
    required this.semanticLabel,
    this.maxVisible = 3,
  });

  final List<String> initials;
  final String semanticLabel;
  final int maxVisible;

  /// Visible part of each avatar after the overlap (40 − 10).
  static const double _step = UsaydSize.avatar - 10;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final labels = [
      ...initials.take(maxVisible),
      if (initials.length > maxVisible) '+${initials.length - maxVisible}',
    ];
    final more = initials.length > maxVisible;
    final width = labels.isEmpty
        ? 0.0
        : UsaydSize.avatar + _step * (labels.length - 1);
    return Semantics(
      label: semanticLabel,
      image: true,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(UsaydSpace.s4),
        decoration: BoxDecoration(
          color: c.bgRaised.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(UsaydRadius.full),
          border: Border.all(color: c.line),
        ),
        child: SizedBox(
          width: width,
          height: UsaydSize.avatar,
          child: Stack(
            children: [
              for (var i = 0; i < labels.length; i++)
                PositionedDirectional(
                  start: _step * i,
                  top: 0,
                  child: _InitialsAvatar(
                    text: labels[i],
                    more: more && i == labels.length - 1,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
