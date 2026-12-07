part of '../chat_thread_screen.dart';

/// The header's more menu: pin, mute, and help & support.
Future<void> _showThreadMenu(BuildContext context, ThreadViewModel viewModel) {
  final c = viewModel.thread.state.data?.conversation;
  if (c == null) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) {
      final l10n = sheet.l10n;
      void run(VoidCallback action) {
        Navigator.of(sheet).pop();
        action();
      }

      final rows = [
        (
          c.pinned ? UsaydIcons.pinOff : UsaydIcons.pin,
          l10n.chatAction(c.pinned ? 'unpin' : 'pin'),
          () => unawaited(viewModel.togglePin()),
        ),
        (
          c.muted ? UsaydIcons.bell : UsaydIcons.bellOff,
          l10n.chatAction(c.muted ? 'unmute' : 'mute'),
          () => unawaited(viewModel.toggleMute()),
        ),
        (
          UsaydIcons.lifeBuoy,
          l10n.commonHelpSupport,
          () => unawaited(context.push(AppRoute.web(WebDestination.support))),
        ),
      ];
      return SafeArea(
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            UsaydSpace.gutter,
            0,
            UsaydSpace.gutter,
            UsaydSpace.s16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, (icon, title, action)) in rows.indexed)
                ListRow(
                  title: title,
                  leadingIcon: icon,
                  showDivider: i < rows.length - 1,
                  onTap: () => run(action),
                ),
            ],
          ),
        ),
      );
    },
  );
}

/// Back to the latest message, with how many arrived while away.
class _LatestButton extends StatelessWidget {
  const _LatestButton({
    required this.visible,
    required this.unseen,
    required this.onTap,
  });

  final bool visible;
  final int unseen;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    final motion = context.motion;
    // Hidden, it is neither tappable nor announced.
    return ExcludeSemantics(
      excluding: !visible,
      child: IgnorePointer(
        ignoring: !visible,
        child: AnimatedScale(
          scale: visible ? 1 : 0.6,
          duration: motion.base,
          curve: UsaydMotion.standardCurve,
          child: AnimatedOpacity(
            opacity: visible ? 1 : 0,
            duration: motion.base,
            child: Semantics(
              button: true,
              excludeSemantics: true,
              label: chatSpoken(context, [
                l10n.chatLatest,
                if (unseen > 0)
                  l10n.chatNewMessages(unseen, context.fmt.count(unseen)),
              ]),
              onTap: onTap,
              child: GestureDetector(
                onTap: onTap,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: UsaydSize.touchMin,
                      height: UsaydSize.touchMin,
                      decoration: BoxDecoration(
                        color: c.bgRaised,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.line),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(
                              alpha: c.isDark ? 0.4 : 0.12,
                            ),
                            blurRadius: 14,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: UsaydIcon(
                        UsaydIcons.chevronDown,
                        size: UsaydSize.iconM,
                        color: c.txBrand,
                      ),
                    ),
                    if (unseen > 0)
                      PositionedDirectional(
                        top: -4,
                        end: -4,
                        child: Container(
                          constraints: const BoxConstraints(minWidth: 20),
                          padding: const EdgeInsets.symmetric(
                            horizontal: UsaydSpace.s4,
                            vertical: UsaydSpace.s2,
                          ),
                          decoration: BoxDecoration(
                            color: c.lamp,
                            borderRadius: BorderRadius.circular(
                              UsaydRadius.full,
                            ),
                          ),
                          child: Text(
                            context.fmt.count(unseen),
                            textAlign: TextAlign.center,
                            style: context.type.labelS.copyWith(
                              color: c.onLamp,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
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

/// Loading: bubble-shaped placeholders on both sides.
class _ThreadSkeleton extends StatelessWidget {
  const _ThreadSkeleton();

  static const _rows = [
    (false, 0.62, 52.0),
    (true, 0.48, 40.0),
    (true, 0.7, 64.0),
    (false, 0.4, 40.0),
    (false, 0.66, 76.0),
    (true, 0.52, 40.0),
  ];

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.stateLoading,
    child: ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) => ListView(
          reverse: true,
          physics: const NeverScrollableScrollPhysics(),
          padding: const EdgeInsets.all(UsaydSpace.gutter),
          children: [
            for (final (mine, width, height) in _rows)
              Padding(
                padding: const EdgeInsets.only(top: UsaydSpace.s10),
                child: Align(
                  alignment: mine
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: SkeletonBlock(
                    width: box.maxWidth * width,
                    height: height,
                    radius: ChatBubbleBorder.radius,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
