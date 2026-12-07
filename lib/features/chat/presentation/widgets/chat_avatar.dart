import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../domain/entities/chat_entities.dart';

/// Initials on a soft tone picked from the person's id (stable per person),
/// with an online dot. Initials only — no photos without written rights.
class ChatAvatar extends StatelessWidget {
  const ChatAvatar({
    super.key,
    required this.person,
    required this.presence,
    this.size = defaultSize,
    this.surface,
  });

  static const double defaultSize = 52;

  final ChatPerson person;
  final Presence presence;
  final double size;

  /// What the avatar sits on: the online dot's ring (raised card by
  /// default, the night colour in a header).
  final Color? surface;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final tones = [
      (c.bgBrandSoft, c.txBrand),
      (c.bgAccentSoft, c.txAccent),
      (c.lockBg, c.lock),
      (c.clayBg, c.clay),
      (c.aiBg, c.ai),
      (c.infoBg, c.info),
    ];
    final (bg, fg) =
        tones[person.id.codeUnits.fold(0, (a, b) => a + b) % tones.length];
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [bg, Color.lerp(bg, fg, 0.16)!],
                  ),
                  border: Border.all(color: fg.withValues(alpha: 0.18)),
                ),
                child: Center(
                  child: Text(
                    _initials(person.name),
                    maxLines: 1,
                    style:
                        (size < defaultSize
                                ? context.type.label
                                : context.type.title)
                            .copyWith(
                              color: fg,
                              fontWeight: FontWeight.w700,
                              height: 1,
                            ),
                  ),
                ),
              ),
            ),
            if (presence.online)
              PositionedDirectional(
                end: 1,
                bottom: 1,
                child: Container(
                  width: size * 0.27,
                  height: size * 0.27,
                  decoration: BoxDecoration(
                    color: c.ok,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: surface ?? c.bgRaised,
                      width: 2.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One Arabic letter (joined letters would read as a word), or two Latin
/// initials.
String _initials(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  final first = words.first.characters.first;
  if (!RegExp('[A-Za-z]').hasMatch(first) || words.length < 2) return first;
  return '$first${words[1].characters.first}'.toUpperCase();
}
