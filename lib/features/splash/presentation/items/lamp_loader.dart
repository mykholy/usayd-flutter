part of '../splash_screen.dart';

/// Three-lamp loader + “Preparing your wird…” + version (role=status).
class _LampLoader extends StatefulWidget {
  const _LampLoader({required this.version});

  final String version;

  @override
  State<_LampLoader> createState() => _LampLoaderState();
}

class _LampLoaderState extends State<_LampLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    if (motion.enabled) {
      _c
        ..duration = motion.lampDot
        ..repeat();
    } else {
      _c
        ..stop()
        ..value = 0.25;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _dot(int i) {
    final p = (_c.value - i * 0.143) % 1;
    return 0.25 + 0.75 * (p < 0.5 ? p * 2 : (1 - p) * 2);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final caption = context.type.caption.copyWith(
      color: UsaydPalette.nightText3,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: UsaydSpace.s32),
      child: Semantics(
        liveRegion: true,
        label: l10n.splashPreparing,
        child: Column(
          spacing: UsaydSpace.s12,
          children: [
            ExcludeSemantics(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: UsaydSpace.s10,
                  children: [
                    for (var i = 0; i < 3; i++)
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: UsaydPalette.nightLamp.withValues(
                            alpha: _dot(i),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            ExcludeSemantics(child: Text(l10n.splashPreparing, style: caption)),
            Text(l10n.splashVersion(widget.version), style: caption),
          ],
        ),
      ),
    );
  }
}
