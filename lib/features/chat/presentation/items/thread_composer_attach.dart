part of '../chat_thread_screen.dart';

/// Attaching from the composer (USYD-768): the paperclip opens a sheet with
/// Camera, Photo, Video and File; what is picked or taken goes out at once,
/// as a reply while replying. Production has no picker yet, so it says
/// attaching is coming.
mixin _ComposerAttach on State<_Composer> {
  Future<void> _attach() async {
    unawaited(HapticFeedback.selectionClick());
    final choice = await showModalBottomSheet<_AttachChoice>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => const _AttachSheet(),
    );
    if (choice == null || !mounted) return;
    try {
      final picked = await sl<ChatMediaPicker>().pick(
        choice.kind,
        camera: choice == _AttachChoice.camera,
      );
      if (picked != null && mounted) widget.viewModel.sendMedia(picked);
    } on Failure {
      if (mounted) {
        widget.say(UsaydIcons.paperclip, context.l10n.chatAttachSoon);
      }
    }
  }
}

/// The attach sheet's rows: a photo taken with the camera, or a photo, a
/// video or a file from the device.
enum _AttachChoice {
  camera(MessageKind.image),
  image(MessageKind.image),
  video(MessageKind.video),
  file(MessageKind.file);

  const _AttachChoice(this.kind);

  final MessageKind kind;
}

/// Camera, Photo, Video or File; the sheet closes with the choice.
class _AttachSheet extends StatelessWidget {
  const _AttachSheet();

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
          for (final choice in _AttachChoice.values)
            ListRow(
              title: choice == _AttachChoice.camera
                  ? context.l10n.chatAttachCamera
                  : context.l10n.chatKind(choice.kind.name),
              leadingIcon: choice == _AttachChoice.camera
                  ? UsaydIcons.camera
                  : chatKindIcon(choice.kind),
              showDivider: choice != _AttachChoice.values.last,
              onTap: () => Navigator.of(context).pop(choice),
            ),
        ],
      ),
    ),
  );
}
