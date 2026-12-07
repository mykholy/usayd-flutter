import '../../features/chat/domain/chat_media_picker.dart';
import '../../features/chat/domain/entities/chat_entities.dart';

/// SAMPLE picker for dev builds and tests (USYD-768): each kind gives the
/// same sample file, with no real bytes behind it.
class FixtureChatMediaPicker implements ChatMediaPicker {
  /// What was asked for, newest last, and the photos taken (tests).
  final asked = <MessageKind>[];
  int shots = 0;

  @override
  Future<PickedMedia?> pick(MessageKind kind, {bool camera = false}) async {
    asked.add(kind);
    if (camera) {
      shots++;
      return (
        kind: MessageKind.image,
        file: AttachmentBody(
          name: 'camera-$shots.jpg',
          bytes: 980000,
          mime: 'image/jpeg',
          aspect: 3 / 4,
          localPath: 'sample://camera-$shots.jpg',
        ),
        length: null,
      );
    }
    return switch (kind) {
      MessageKind.image => (
        kind: kind,
        file: const AttachmentBody(
          name: 'IMG_2107.jpg',
          bytes: 1240000,
          mime: 'image/jpeg',
          aspect: 3 / 4,
          localPath: 'sample://IMG_2107.jpg',
        ),
        length: null,
      ),
      MessageKind.video => (
        kind: kind,
        file: const AttachmentBody(
          name: 'تلاوتي.mp4',
          bytes: 3460000,
          mime: 'video/mp4',
          aspect: 9 / 16,
          localPath: 'sample://recitation.mp4',
        ),
        length: const Duration(seconds: 24),
      ),
      _ => (
        kind: MessageKind.file,
        file: const AttachmentBody(
          name: 'ورقة المراجعة.pdf',
          bytes: 184320,
          mime: 'application/pdf',
          localPath: 'sample://review.pdf',
        ),
        length: null,
      ),
    };
  }
}
