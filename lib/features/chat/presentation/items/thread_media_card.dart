part of '../chat_thread_screen.dart';

/// A photo in its bubble (USYD-768): the picture in its own shape, rounded,
/// with any caption under it as the bubble's text. Until the picture
/// arrives (and in samples) a soft tile with the photo icon keeps its
/// place. A tap opens it.
class _PhotoCard extends StatelessWidget {
  const _PhotoCard({
    required this.media,
    required this.mine,
    required this.onOpen,
  });

  final AttachmentBody media;
  final bool mine;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) => _MediaFrame(
    media: media,
    picture: media.thumbnailUrl ?? media.url,
    icon: UsaydIcons.image,
    mine: mine,
    onTap: onOpen,
  );
}

/// A short video (USYD-768): its first frame, a round play button and its
/// length. A tap plays it.
class _VideoCard extends StatelessWidget {
  const _VideoCard({
    required this.media,
    required this.length,
    required this.mine,
    required this.onPlay,
  });

  final AttachmentBody media;
  final Duration? length;
  final bool mine;
  final VoidCallback onPlay;

  @override
  Widget build(BuildContext context) {
    final clock = chatClock(context, length);
    return _MediaFrame(
      media: media,
      picture: media.thumbnailUrl,
      icon: UsaydIcons.video,
      mine: mine,
      night: true,
      onTap: onPlay,
      overlay: Stack(
        children: [
          Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.45),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.7),
                  width: 1.5,
                ),
              ),
              child: const Padding(
                padding: EdgeInsets.all(UsaydSpace.s14),
                child: UsaydIcon(
                  UsaydIcons.play,
                  size: UsaydSize.iconL,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          if (clock != null)
            PositionedDirectional(
              end: UsaydSpace.s8,
              bottom: UsaydSpace.s8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(UsaydRadius.full),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: UsaydSpace.s8,
                    vertical: UsaydSpace.s2,
                  ),
                  child: Text(
                    clock,
                    style: context.type.caption.copyWith(
                      color: Colors.white,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The rounded frame of a photo or a video, in the media's shape (kept
/// between portrait 3:4 and wide 19:10, and at most [_maxHeight] tall).
/// The picture loads over a tile with [icon] (none under an [overlay]); a
/// picture that fails leaves the tile.
class _MediaFrame extends StatelessWidget {
  const _MediaFrame({
    required this.media,
    required this.picture,
    required this.icon,
    required this.mine,
    required this.onTap,
    this.night = false,
    this.overlay,
  });

  final AttachmentBody media;
  final String? picture;
  final IconData icon;
  final bool mine;
  final VoidCallback onTap;

  /// A dark tile (videos) instead of the soft one.
  final bool night;
  final Widget? overlay;

  static const _maxHeight = 300.0;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final picture = this.picture;
    final overlay = this.overlay;
    final tile = night
        ? [c.bgBrand, Color.lerp(c.bgBrand, Colors.black, 0.35)!]
        : mine
        ? [
            c.txOnBrand.withValues(alpha: 0.14),
            c.txOnBrand.withValues(alpha: 0.06),
          ]
        : [c.bgSunken, c.bgSubtle];
    return ConstrainedBox(
      constraints: const BoxConstraints(maxHeight: _maxHeight),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(UsaydRadius.md),
        child: AspectRatio(
          aspectRatio: (media.aspect ?? 4 / 3).clamp(3 / 4, 1.9),
          child: Stack(
            fit: StackFit.expand,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: tile,
                  ),
                ),
                child: overlay != null
                    ? null
                    : Center(
                        child: UsaydIcon(
                          icon,
                          size: UsaydSize.iconL * 1.5,
                          color: night || mine ? c.txOnBrand2 : c.tx3,
                        ),
                      ),
              ),
              if (picture != null)
                Image.network(
                  picture,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                  errorBuilder: (context, error, stack) =>
                      const SizedBox.shrink(),
                ),
              ?overlay,
              Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: onTap),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
