part of '../chat_thread_screen.dart';

/// A file in its bubble (USYD-768): a badge with its type (“PDF”), its name
/// and its size. A tap opens it.
class _FileCard extends StatelessWidget {
  const _FileCard({
    required this.media,
    required this.mine,
    required this.onOpen,
  });

  final AttachmentBody media;
  final bool mine;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final type = media.extension;
    final fg = mine ? c.txOnBrand : c.tx;
    final quiet = mine ? c.txOnBrand2 : c.tx3;
    final accent = mine ? c.lamp : c.txBrand;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(UsaydRadius.md),
        child: Ink(
          decoration: BoxDecoration(
            color: mine ? c.txOnBrand.withValues(alpha: 0.08) : c.bgSunken,
            borderRadius: BorderRadius.circular(UsaydRadius.md),
          ),
          padding: const EdgeInsets.all(UsaydSpace.s10),
          child: Row(
            spacing: UsaydSpace.s10,
            children: [
              Container(
                width: UsaydSize.iconBox,
                height: UsaydSize.iconBox,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: mine ? 0.18 : 0.12),
                  borderRadius: BorderRadius.circular(UsaydRadius.sm),
                ),
                child: type == null || type.length > 4
                    ? UsaydIcon(
                        UsaydIcons.fileText,
                        size: UsaydSize.iconM,
                        color: accent,
                      )
                    : Text(
                        type,
                        style: t.caption.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: UsaydSpace.s2,
                  children: [
                    Text(
                      media.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t.labelS.copyWith(
                        color: fg,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      [
                        chatFileSize(context, media.bytes),
                        ?type,
                      ].join(context.l10n.commonSeparator),
                      style: t.caption.copyWith(color: quiet),
                    ),
                  ],
                ),
              ),
              UsaydIcon(
                UsaydIcons.download,
                size: UsaydSize.iconM,
                color: accent,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
