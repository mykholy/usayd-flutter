import 'package:material_ui/material_ui.dart';

import '../../../../core/design_system/design_system.dart';
import '../../../../shared/widgets/context_format.dart';
import '../../domain/entities/chat_entities.dart';

/// Clock, ✓, ✓✓ grey, ✓✓ brand (read) or an alert when sending failed.
class DeliveryTick extends StatelessWidget {
  const DeliveryTick({super.key, required this.status, this.onBrand = false});

  final DeliveryStatus status;

  /// On my own (brand-coloured) bubble: light ticks, read in lamp gold.
  final bool onBrand;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final quiet = onBrand ? c.txOnBrand2 : c.tx3;
    final (icon, color) = switch (status) {
      DeliveryStatus.sending => (UsaydIcons.clock, quiet),
      DeliveryStatus.sent => (UsaydIcons.check, quiet),
      DeliveryStatus.delivered => (UsaydIcons.checkCheck, quiet),
      DeliveryStatus.read => (
        UsaydIcons.checkCheck,
        onBrand ? c.lamp : c.txBrand,
      ),
      DeliveryStatus.failed => (
        UsaydIcons.circleAlert,
        onBrand ? c.onErr : c.err,
      ),
    };
    return UsaydIcon(icon, size: UsaydSize.iconS, color: color);
  }
}

IconData? chatKindIcon(MessageKind kind) => switch (kind) {
  MessageKind.text => null,
  MessageKind.voice => UsaydIcons.mic,
  MessageKind.image => UsaydIcons.image,
  MessageKind.video => UsaydIcons.video,
  MessageKind.file => UsaydIcons.paperclip,
  MessageKind.recitation => UsaydIcons.audioLines,
  MessageKind.homework => UsaydIcons.clipboardCheck,
  MessageKind.quran => UsaydIcons.bookOpenText,
  MessageKind.lesson => UsaydIcons.notebookPen,
  MessageKind.system => UsaydIcons.sparkles,
};

/// “Recitation · Al-Mulk 1–10 · 1:24”; plain text for text messages.
String chatMessageSummary(BuildContext context, ChatMessage m) => m.deleted
    ? context.l10n.chatDeleted
    : _summary(context, m.kind, m.text, m.duration);

/// The same for the message a reply quotes.
String chatQuoteSummary(BuildContext context, MessageQuote q) =>
    _summary(context, q.kind, q.text, q.duration);

String _summary(
  BuildContext context,
  MessageKind kind,
  String text,
  Duration? duration,
) => [
  if (kind != MessageKind.text) context.l10n.chatKind(kind.name),
  if (text.isNotEmpty) text,
  ?chatClock(context, duration),
].join(context.l10n.commonSeparator);

/// “Recitation · 1:24”: the kind and the length, without the text.
String chatKindLabel(BuildContext context, ChatMessage m) => [
  context.l10n.chatKind(m.kind.name),
  ?chatClock(context, m.duration),
].join(context.l10n.commonSeparator);

/// “1:24”, in the UI's digits; null without a length.
String? chatClock(BuildContext context, Duration? d) => d == null
    ? null
    : context.fmt.digits(
        '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}',
      );

/// “240 KB”, “1.8 MB” (Arabic: «١٫٨ م.ب»), for a file's size.
String chatFileSize(BuildContext context, int bytes) {
  const kb = 1024;
  final (value, unit) = bytes >= kb * kb
      ? (bytes / (kb * kb), 'mb')
      : bytes >= kb
      ? (bytes / kb, 'kb')
      : (bytes.toDouble(), 'b');
  var number = unit == 'b' || value >= 10
      ? '${value.round()}'
      : value.toStringAsFixed(1);
  if (number.endsWith('.0')) number = number.substring(0, number.length - 2);
  final local = number.replaceAll('.', context.isRtl ? '٫' : '.');
  return context.l10n.chatFileSize(context.fmt.digits(local), unit);
}

/// “1.5×” (Arabic: «١٫٥×»), for the playback speed.
String chatSpeedLabel(BuildContext context, double speed) {
  final number = speed == speed.roundToDouble()
      ? '${speed.round()}'
      : '$speed'.replaceAll('.', context.isRtl ? '٫' : '.');
  return '${context.fmt.digits(number)}×';
}

/// “7:40 PM” today, “Yesterday”, the weekday within a week, else “2 Dec”.
String chatWhen(BuildContext context, DateTime at, DateTime now, String zone) {
  final fmt = context.fmt;
  if (fmt.isSameLocalDay(at, now, zone)) return fmt.time(at, zone);
  final yesterday = now.subtract(const Duration(days: 1));
  if (fmt.isSameLocalDay(at, yesterday, zone)) {
    return context.l10n.chatYesterday;
  }
  final parts = fmt.dateParts(at, zone);
  if (now.difference(at) < const Duration(days: 6)) return parts.weekday;
  return '${parts.day} ${parts.month}';
}

/// Joins label parts with the language's comma (screen readers pause).
String chatSpoken(BuildContext context, List<String> parts) =>
    parts.join(context.isArabic ? '، ' : ', ');
