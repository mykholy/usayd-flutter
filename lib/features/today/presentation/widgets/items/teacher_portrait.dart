part of '../home_showcase.dart';

/// Faceless Al-Azhar architecture shown behind the placeholder initial.
const _portraitBackdrops = [
  UsaydAssets.photoAzharMinaret,
  UsaydAssets.photoAzharMihrab,
];

/// Teacher portrait in a mihrab [ArchFrame]: the approved [photoUrl] when
/// there is one; otherwise (or if it fails to load) Al-Azhar architecture
/// under a night tint with the name's initial in lamp gold. The backdrop is
/// picked from [seed] so each teacher keeps the same one.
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

  /// Stable id used to pick the backdrop.
  final String seed;
  final String? photoUrl;

  /// Arch outline; lamp on night surfaces (defaults per [ArchFrame]).
  final Color? frameColor;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final url = photoUrl;
    final backdrop =
        _portraitBackdrops[seed.codeUnits.fold(0, (a, b) => a + b) %
            _portraitBackdrops.length];
    final placeholder = _Placeholder(
      name: name,
      height: height,
      backdrop: backdrop,
    );
    return ExcludeSemantics(
      child: ArchFrame(
        width: width,
        height: height,
        frameColor: frameColor,
        child: SizedBox.expand(
          child: url == null
              ? placeholder
              : Image.network(
                  url,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => placeholder,
                ),
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({
    required this.name,
    required this.height,
    required this.backdrop,
  });

  final String name;
  final double height;
  final String backdrop;

  @override
  Widget build(BuildContext context) {
    final initial = name.isEmpty ? '' : String.fromCharCode(name.runes.first);
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          backdrop,
          fit: BoxFit.cover,
          cacheWidth: 240,
          color: UsaydPalette.nightBrand.withValues(alpha: 0.62),
          colorBlendMode: BlendMode.srcOver,
          errorBuilder: (_, _, _) =>
              const ColoredBox(color: UsaydPalette.nightBrand),
        ),
        Padding(
          padding: EdgeInsets.only(top: height * 0.2),
          child: Center(
            child: Text(
              initial,
              textScaler: TextScaler.noScaling,
              style: context.type.h1.copyWith(
                color: UsaydPalette.nightLamp,
                fontSize: height * 0.36,
                height: 1,
                shadows: const [
                  Shadow(color: UsaydPalette.nightBrand, blurRadius: 8),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
