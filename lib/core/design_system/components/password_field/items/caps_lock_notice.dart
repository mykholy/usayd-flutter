part of '../password_field.dart';

/// Warning shown while the field is focused and Caps Lock is on (hardware
/// keyboards). Announced politely; icon + text, never colour alone.
class _CapsLockNotice extends StatelessWidget {
  const _CapsLockNotice();

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Semantics(
      liveRegion: true,
      child: Row(
        spacing: UsaydSpace.s6,
        children: [
          Icon(UsaydIcons.arrowBigUpDash, size: UsaydSize.iconS, color: c.warn),
          Expanded(
            child: Text(
              context.l10n.passwordCapsLock,
              style: context.type.caption.copyWith(
                color: c.tx,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
