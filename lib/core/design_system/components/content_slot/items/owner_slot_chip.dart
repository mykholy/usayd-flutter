part of '../content_slot.dart';

/// Dev-only amber marker for owner content (`.u-slot.req`).
class _OwnerSlotChip extends StatelessWidget {
  const _OwnerSlotChip({required this.slotKey});

  final String slotKey;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: UsaydSpace.s6,
          vertical: UsaydSpace.s2,
        ),
        decoration: BoxDecoration(
          color: c.warnBg,
          borderRadius: BorderRadius.circular(UsaydRadius.sm),
          border: Border.all(color: c.warn),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: UsaydSpace.s4,
          children: [
            Icon(UsaydIcons.star, size: 10, color: c.warn),
            Flexible(
              child: Text(
                '$slotKey · ${context.l10n.commonOwnerContent}',
                style: context.type.caption.copyWith(color: c.warn),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
