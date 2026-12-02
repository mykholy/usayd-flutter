part of '../otp_screen.dart';

/// Success: a check that scales in with a soft overshoot, then the message.
class _OtpVerified extends StatelessWidget {
  const _OtpVerified();

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final motion = context.motion;
    return Semantics(
      key: const ValueKey('ok'),
      liveRegion: true,
      child: Column(
        spacing: UsaydSpace.s10,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: motion.enabled ? 0 : 1, end: 1),
            duration: motion.enabled
                ? const Duration(milliseconds: 600)
                : Duration.zero,
            curve: Curves.elasticOut,
            builder: (context, v, child) =>
                Transform.scale(scale: v, child: child),
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: c.ok,
                boxShadow: [
                  BoxShadow(
                    color: c.ok.withValues(alpha: 0.35),
                    blurRadius: 18,
                  ),
                ],
              ),
              child: const Icon(
                UsaydIcons.check,
                size: 34,
                color: UsaydPalette.onOk,
              ),
            ),
          ),
          Text(
            context.l10n.otpVerified,
            style: context.type.title.copyWith(color: c.ok),
          ),
        ],
      ),
    );
  }
}
