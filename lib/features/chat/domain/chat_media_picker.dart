import 'entities/chat_entities.dart';

/// What the learner chose to send (USYD-768): a photo, a short video or a
/// file from the device, with its length for a video.
typedef PickedMedia = ({
  MessageKind kind,
  AttachmentBody file,
  Duration? length,
});

/// Picks a photo, a video or a file on the device, or takes a photo with
/// the camera (USYD-768). Production has no picker until the media
/// packages are approved, so [pick] fails with NOT_INTEGRATED there; dev
/// builds pick sample files.
abstract interface class ChatMediaPicker {
  /// [kind] is image, video or file; with [camera], an image is taken with
  /// the camera instead. Null when the learner cancels.
  Future<PickedMedia?> pick(MessageKind kind, {bool camera = false});
}
