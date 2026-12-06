part of '../otp_screen.dart';

/// Hero badge: a lamp-gold glow that breathes behind the mail icon
/// (`u-glow` 4.2 s), static with reduced motion. Decorative.
class _OtpBadge extends StatefulWidget {
  const _OtpBadge();

  @override
  State<_OtpBadge> createState() => _OtpBadgeState();
}

class _OtpBadgeState extends State<_OtpBadge>
    with SingleTickerProviderStateMixin {
  late final _glow = AnimationController(vsync: this);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final motion = context.motion;
    if (motion.enabled) {
      _glow
        ..duration = motion.lampGlow
        ..repeat(reverse: true);
    } else {
      _glow
        ..stop()
        ..value = 1;
    }
  }

  @override
  void dispose() {
    _glow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final night = context.onNight;
    return Column(
      spacing: UsaydSpace.s12,
      children: [
        ExcludeSemantics(
          child: AnimatedBuilder(
            animation: _glow,
            builder: (context, child) {
              final v = Curves.easeInOut.transform(_glow.value);
              return Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: night ? UsaydPalette.glassFill : c.bgRaised,
                  border: Border.all(
                    color: night ? UsaydPalette.glassBorder : c.line,
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: c.lamp.withValues(alpha: 0.14 + 0.18 * v),
                      blurRadius: 24 + 18 * v,
                      spreadRadius: 2 + 6 * v,
                    ),
                  ],
                ),
                child: Transform.scale(scale: 0.94 + 0.08 * v, child: child),
              );
            },
            child: Icon(
              UsaydIcons.mailCheck,
              size: 40,
              color: night ? c.lamp : c.txAccent,
            ),
          ),
        ),
        const AuthOrnament(),
        Text(
          context.l10n.otpSubtitle,
          textAlign: TextAlign.center,
          style: context.type.bodyS.copyWith(color: context.surfaceTx2),
        ),
      ],
    );
  }
}
