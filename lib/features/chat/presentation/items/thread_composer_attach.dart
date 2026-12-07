part of '../chat_thread_screen.dart';

/// Attaching from the composer (USYD-768): the paperclip opens a sheet with
/// Photo, Video and File; what is picked goes out at once, as a reply while
/// replying. Production has no picker yet, so it says attaching is coming.
mixin _ComposerAttach on State<_Composer> {
  Future<void> _attach() async {
    unawaited(HapticFeedback.selectionClick());
    final kind = await showModalBottomSheet<MessageKind>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => const _AttachSheet(),
    );
    if (kind == null || !mounted) return;
    try {
      final picked = await sl<ChatMediaPicker>().pick(kind);
      if (picked != null && mounted) widget.viewModel.sendMedia(picked);
    } on Failure {
      if (mounted) {
        widget.say(UsaydIcons.paperclip, context.l10n.chatAttachSoon);
      }
    }
  }
}

/// Photo, Video or File; the sheet closes with the choice.
class _AttachSheet extends StatelessWidget {
  const _AttachSheet();

  static const _kinds = [
    MessageKind.image,
    MessageKind.video,
    MessageKind.file,
  ];

  @override
  Widget build(BuildContext context) => SafeArea(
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
          Semantics(
            header: true,
            child: Text(context.l10n.chatAttach, style: context.type.h3),
          ),
          for (final (i, kind) in _kinds.indexed)
            ListRow(
              title: context.l10n.chatKind(kind.name),
              leadingIcon: chatKindIcon(kind),
              showDivider: i < _kinds.length - 1,
              onTap: () => Navigator.of(context).pop(kind),
            ),
        ],
      ),
    ),
  );
}
