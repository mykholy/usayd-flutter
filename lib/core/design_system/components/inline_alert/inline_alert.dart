import 'package:material_ui/material_ui.dart';

import '../../foundation/usayd_icon.dart';
import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_spacing.dart';

/// Alert tones (`.u-alert.*`).
enum AlertTone { info, ok, warn, err, ai, lock, offline }

/// Inline alert: icon + title + body + optional action. Announced as a status.
class InlineAlert extends StatelessWidget {
  const InlineAlert({
    super.key,
    required this.title,
    this.body,
    this.tone = AlertTone.info,
    this.action,
  });

  final String title;
  final String? body;
  final AlertTone tone;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final (bg, fg, icon) = switch (tone) {
      AlertTone.info => (c.infoBg, c.info, UsaydIcons.info),
      AlertTone.ok => (c.okBg, c.ok, UsaydIcons.circleCheck),
      AlertTone.warn => (c.warnBg, c.warn, UsaydIcons.triangleAlert),
      AlertTone.err => (c.errBg, c.err, UsaydIcons.circleAlert),
      AlertTone.ai => (c.aiBg, c.ai, UsaydIcons.sparkles),
      AlertTone.lock => (c.lockBg, c.lock, UsaydIcons.lock),
      AlertTone.offline => (c.lockBg, c.lock, UsaydIcons.wifiOff),
    };
    final text = body;
    final end = action;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: UsaydSpace.s16,
          vertical: UsaydSpace.s14,
        ),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(UsaydRadius.md),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: UsaydSpace.s12,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: UsaydSpace.s4),
              child: UsaydIcon(icon, color: fg),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: UsaydSpace.s2,
                children: [
                  Text(title, style: t.title.copyWith(color: fg)),
                  if (text != null)
                    Text(text, style: t.bodyS.copyWith(color: c.tx)),
                  ?end,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
