part of '../home_showcase.dart';

/// Teacher portrait: a round avatar showing the approved [photoUrl] when
/// there is one; otherwise (or if it fails to load) the name's initial on a
/// soft colour picked from [seed], so each teacher keeps the same one.
/// Decorative — the card states the name in text.
class TeacherPortrait extends StatelessWidget {
  const TeacherPortrait({
    super.key,
    required this.name,
    this.seed = '',
    this.photoUrl,
    this.frameColor,
    this.width = 72,
    this.height = 88,
  });

  final String name;

  /// Stable id used to pick the placeholder colour.
  final String seed;
  final String? photoUrl;

  /// Ring around the avatar; a sand hairline by default.
  final Color? frameColor;

  /// The avatar is a circle [width] wide; [height] reserves the space the
  /// arch portrait used, so existing layouts keep their rhythm.
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final url = photoUrl;
    final tones = [c.warnBg, c.okBg, c.infoBg, c.clayBg];
    final tone = tones[seed.codeUnits.fold(0, (a, b) => a + b) % tones.length];
    final placeholder = _Placeholder(name: name, size: width, color: tone);
    final ring = frameColor;
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: height < width ? width : height,
        child: Center(
          child: Container(
            width: width,
            height: width,
            padding: EdgeInsets.all(ring == null ? 0 : 3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: ring ?? c.bgRaised,
              border: ring == null ? Border.all(color: c.line, width: 2) : null,
            ),
            child: ClipOval(
              child: url == null
                  ? placeholder
                  : Image.network(
                      url,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => placeholder,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.name,
    required this.size,
    required this.color,
  });

  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '' : String.fromCharCode(name.runes.first);
    return ColoredBox(
      color: color,
      child: Center(
        child: Text(
          initial,
          textScaler: TextScaler.noScaling,
          style: context.type.h1.copyWith(
            color: context.tokens.tx,
            fontSize: size * 0.4,
            height: 1,
          ),
        ),
      ),
    );
  }
}
