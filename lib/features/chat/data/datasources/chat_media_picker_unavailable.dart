import 'package:usayd_flutter/core/common/models/failure.dart';

import '../../domain/chat_media_picker.dart';
import '../../domain/entities/chat_entities.dart';

/// Production until the media packages and the upload contract are
/// approved (USYD-757, USYD-768): nothing is picked, and [pick] fails with
/// NOT_INTEGRATED so the composer can say so.
class UnavailableChatMediaPicker implements ChatMediaPicker {
  const UnavailableChatMediaPicker();

  @override
  Future<PickedMedia?> pick(MessageKind kind, {bool camera = false}) =>
      Future.error(const Failure.notIntegrated());
}
