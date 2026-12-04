part of '../password_field.dart';

/// Full-height reveal segment. The eye swaps with a quick scale + fade; the
/// accessible name says what the tap will do (“Show” / “Hide password”) and
/// the toggled state mirrors `aria-pressed`.
class _PasswordRevealToggle extends StatelessWidget {
  const _PasswordRevealToggle({
    required this.revealed,
    required this.enabled,
    required this.onPressed,
  });

  final bool revealed;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    return Semantics(
      button: true,
      toggled: revealed,
      label: revealed ? l10n.passwordHide : l10n.loginShowPassword,
      onTap: enabled ? onPressed : null,
      excludeSemantics: true,
      child: InkWell(
        onTap: enabled ? onPressed : null,
        child: Container(
          constraints: const BoxConstraints(minHeight: UsaydSize.touchMin),

          alignment: Alignment.center,
          child: AnimatedSwitcher(
            duration: context.motion.base,
            transitionBuilder: (child, animation) => FadeTransition(
              opacity: animation,
              child: ScaleTransition(
                scale: Tween(begin: 0.6, end: 1.0).animate(animation),
                child: child,
              ),
            ),
            child: Icon(
              revealed ? UsaydIcons.eyeOff : UsaydIcons.eye,
              key: ValueKey(revealed),
              size: UsaydSize.iconM,
              color: revealed ? c.txAccent : c.tx2,
            ),
          ),
        ),
      ),
    );
  }
}
