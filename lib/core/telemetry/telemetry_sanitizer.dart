/// Redacts content that must never leave the device in crash reports or
/// logs (USYD-82: no raw Quran/audio leakage): Arabic script (Quran text,
/// names, user content), links, audio file references, e-mail addresses,
/// tokens and long numbers. English error text and type names stay, so
/// reports remain useful. Stack traces are not passed through here: they
/// carry code locations only.
String sanitizeTelemetryText(String input, {int maxLength = 1000}) {
  var out = input;
  for (final (pattern, replacement) in _rules) {
    out = out.replaceAll(pattern, replacement);
  }
  return out.length > maxLength ? '${out.substring(0, maxLength)}…' : out;
}

// Arabic, Arabic Supplement, Arabic Extended-A and Presentation Forms A/B:
// letters, tashkeel, Quranic annotation marks and Arabic-Indic digits.
const _arabic =
    r'؀-ۿݐ-ݿࡰ-࢟ࢠ-ࣿ'
    r'ﭐ-﷿ﹰ-﻿';

final _rules = <(RegExp, String)>[
  (RegExp(r'eyJ[\w-]+\.[\w-]+\.[\w-]*'), '[token]'),
  (RegExp(r'\bbearer\s+\S+', caseSensitive: false), 'Bearer [token]'),
  (RegExp(r'\b[a-z][a-z0-9+.-]*://\S+', caseSensitive: false), '[url]'),
  (
    RegExp(
      r'''[^\s"'()<>]+\.(?:m4a|aac|wav|mp3|opus|ogg|oga|flac|caf|amr|webm|3gp)\b''',
      caseSensitive: false,
    ),
    '[audio]',
  ),
  (RegExp(r'[\w.+-]+@[\w-]+(?:\.[\w-]+)+'), '[email]'),
  (RegExp('[$_arabic]+(?:\\s+[$_arabic]+)*'), '[arabic]'),
  (RegExp(r'\+?\d[\d\s-]{6,}\d'), '[number]'),
];

/// URL for a network metric: scheme, host, port and path only (no user
/// info, query or fragment). Path segments that are not plain lowercase
/// words (`api`, `v1`, `bookings`, `refresh-token`) become `{id}`, so IDs,
/// UUIDs, tokens, e-mails and Arabic slugs never leave the device.
String sanitizeMetricUrl(Uri url) {
  final path = url.pathSegments
      .map((s) => _safeSegment.hasMatch(s) ? s : '{id}')
      .join('/');
  return Uri(
    scheme: url.scheme,
    host: url.host,
    port: url.hasPort ? url.port : null,
    path: path.isEmpty ? '' : '/$path',
  ).toString().replaceAll('%7B', '{').replaceAll('%7D', '}');
}

// Lowercase words with at most one trailing digit: api, v1, refresh-token.
final _safeSegment = RegExp(r'^[a-z][a-z_-]{0,38}[0-9]?$');

/// The only error type that reaches a crash reporter: the original type
/// name plus a sanitized message.
final class SanitizedError implements Exception {
  factory SanitizedError(Object error) => error is SanitizedError
      ? error
      : SanitizedError._(
          error.runtimeType.toString(),
          sanitizeTelemetryText(error.toString()),
        );

  const SanitizedError._(this.type, this.message);

  final String type;
  final String message;

  @override
  String toString() => message.startsWith(type) ? message : '$type: $message';
}
