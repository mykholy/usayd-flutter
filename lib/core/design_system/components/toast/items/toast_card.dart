part of '../toast_host.dart';

/// The toast itself: a night-glass pill with a tone tile, the text, an
/// optional action, a close button and the countdown line. The tone shows
/// in the icon, the edge and a soft glow underneath. Kids gets a rounder,
/// bigger pill. Read by screen readers as “{tone}: {title}. {message}”.
class _ToastCard extends StatelessWidget {
  const _ToastCard({required this.message, required this.controller});

  final ToastMessage message;
  final ToastController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final t = context.type;
    final kids = context.mode.isKids;
    const night = UsaydColors.dark;
    final (tone, icon, toneLabel) = switch (message.tone) {
      ToastTone.success => (
        night.ok,
        UsaydIcons.circleCheck,
        l10n.toastSuccess,
      ),
      ToastTone.info => (night.info, UsaydIcons.info, l10n.toastInfo),
      ToastTone.warning => (
        night.warn,
        UsaydIcons.triangleAlert,
        l10n.toastWarning,
      ),
      ToastTone.error => (night.err, UsaydIcons.circleX, l10n.toastError),
    };
    final radius = BorderRadius.circular(
      kids ? UsaydRadius.xl : UsaydRadius.lg,
    );
    final surface = kids ? UsaydPalette.kidsNight : UsaydPalette.nightBrand;
    final body = message.message;
    final action = message.actionLabel;
    return Material(
      type: MaterialType.transparency,
      child: Semantics(
        container: true,
        liveRegion: true,
        label: body == null
            ? '$toneLabel: ${message.title}'
            : '$toneLabel: ${message.title}. $body',
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: tone.withValues(alpha: 0.22),
                blurRadius: 28,
                spreadRadius: -6,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: UsaydPalette.videoStage.withValues(alpha: 0.32),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: surface.withValues(alpha: 0.93),
                  borderRadius: radius,
                  border: Border.all(color: tone.withValues(alpha: 0.4)),
                ),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(
                        UsaydSpace.s12,
                        UsaydSpace.s10,
                        UsaydSpace.s4,
                        UsaydSpace.s10,
                      ),
                      child: Row(
                        spacing: UsaydSpace.s12,
                        children: [
                          _ToneTile(icon: icon, tone: tone, kids: kids),
                          Expanded(
                            child: ExcludeSemantics(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: UsaydSpace.s2,
                                children: [
                                  Text(
                                    message.title,
                                    style: (kids ? t.title : t.label).copyWith(
                                      color: UsaydPalette.nightText,
                                    ),
                                  ),
                                  if (body != null)
                                    Text(
                                      body,
                                      style: t.bodyS.copyWith(
                                        color: UsaydPalette.nightText2,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          if (action != null)
                            _ToastButton(
                              label: action,
                              onTap: controller.runAction,
                              child: Text(
                                action,
                                style: t.label.copyWith(color: tone),
                              ),
                            ),
                          _ToastButton(
                            label: l10n.commonClose,
                            onTap: controller.dismiss,
                            child: const UsaydIcon(
                              UsaydIcons.x,
                              size: UsaydSize.iconS,
                              color: UsaydPalette.nightText2,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PositionedDirectional(
                      start: UsaydSpace.s16,
                      end: UsaydSpace.s16,
                      bottom: 0,
                      child: _ToastCountdown(
                        controller: controller,
                        color: tone,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The tone icon on a soft tile; it pops in as the toast lands.
class _ToneTile extends StatelessWidget {
  const _ToneTile({required this.icon, required this.tone, required this.kids});

  final IconData icon;
  final Color tone;
  final bool kids;

  @override
  Widget build(BuildContext context) {
    final motion = context.motion;
    final size = kids ? 44.0 : 36.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: motion.enabled ? 0.5 : 1, end: 1),
      duration: motion.enabled
          ? const Duration(milliseconds: 520)
          : Duration.zero,
      curve: kids ? Curves.elasticOut : Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: SizedBox.square(
        dimension: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.withValues(alpha: 0.16),
            shape: kids ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: kids ? null : BorderRadius.circular(UsaydRadius.ico),
          ),
          child: Center(
            child: UsaydIcon(icon, size: kids ? 24 : 20, color: tone),
          ),
        ),
      ),
    );
  }
}

/// The action and the close button: a real button with the mode's touch
/// target, drawn flat on the glass. Each is its own screen-reader node, so
/// the toast is never read as one big button.
class _ToastButton extends StatelessWidget {
  const _ToastButton({
    required this.label,
    required this.onTap,
    required this.child,
  });

  final String label;
  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final target = context.mode.minTarget;
    return Semantics(
      container: true,
      button: true,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(UsaydRadius.md),
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: target, minHeight: target),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: UsaydSpace.s8),
            child: Center(widthFactor: 1, child: child),
          ),
        ),
      ),
    );
  }
}
