/// What a rich message carries besides its text (USYD-768). The message's
/// kind says which body to expect. A body that does not match the kind is
/// ignored, and a rich message without one still shows its kind and text.
sealed class MessageBody {
  const MessageBody();
}

/// A voice note or a recitation. [waveform] is the loudness over time, one
/// value from 0 to 1 per bar; the length is the message's `duration`.
final class AudioBody extends MessageBody {
  const AudioBody({this.waveform = const [], this.grade, this.file});

  final List<double> waveform;

  /// A recitation the teacher has graded.
  final RecitationGrade? grade;

  /// My own recording (USYD-768): on this device until it is uploaded,
  /// then with its `uploadId`.
  final AttachmentBody? file;

  /// This recording, with [next] as its file.
  AudioBody withFile(AttachmentBody next) =>
      AudioBody(waveform: waveform, grade: grade, file: next);
}

/// The teacher's grade on a recitation, as the server words it (the scale
/// belongs to the curriculum, not the app), and the tajweed points to work
/// on.
class RecitationGrade {
  const RecitationGrade({required this.label, this.notes = const []});

  final String label;
  final List<String> notes;
}

/// A photo, a short video or a file. [url] is null in samples and while my
/// own upload is still on its way.
final class AttachmentBody extends MessageBody {
  const AttachmentBody({
    required this.name,
    required this.bytes,
    this.mime,
    this.aspect,
    this.url,
    this.thumbnailUrl,
    this.localPath,
    this.uploadId,
  });

  final String name;
  final int bytes;
  final String? mime;

  /// Width over height, for photos and videos: the card keeps its shape
  /// before the picture arrives.
  final double? aspect;
  final String? url;
  final String? thumbnailUrl;

  /// My own file on this device, until it is uploaded (USYD-768).
  final String? localPath;

  /// The server's upload once my file is up; `chat:send` carries it, so a
  /// resend does not upload again.
  final String? uploadId;

  /// This file, uploaded as [id].
  AttachmentBody uploaded(String id) => AttachmentBody(
    name: name,
    bytes: bytes,
    mime: mime,
    aspect: aspect,
    url: url,
    thumbnailUrl: thumbnailUrl,
    localPath: localPath,
    uploadId: id,
  );

  /// The extension in capitals (“PDF”), or null.
  String? get extension {
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return null;
    return name.substring(dot + 1).toUpperCase();
  }
}

/// Homework the teacher set: when it is due, and whether the learner has
/// marked it done.
final class HomeworkBody extends MessageBody {
  const HomeworkBody({this.due, this.done = false});

  final DateTime? due;
  final bool done;
}

/// A Qur'an passage, by reference only. The message's text is the
/// server's label (“Al-Mulk 1–10”). The ayah text comes from the approved
/// source behind `quran_source_v1` (O-06): the app never stores or invents
/// it, and shows a placeholder until then.
final class QuranBody extends MessageBody {
  const QuranBody({
    required this.surah,
    required this.fromAyah,
    required this.toAyah,
  });

  final int surah;
  final int fromAyah;
  final int toAyah;
}

/// A lesson summary: the lesson it belongs to, for its report.
final class LessonBody extends MessageBody {
  const LessonBody({required this.lessonId});

  final String lessonId;
}
