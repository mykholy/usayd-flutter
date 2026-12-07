part of '../chat_thread_screen.dart';

/// The longest surah has 286 ayat: a wider range from the server is cut.
const _mostAyat = 286;

/// A Qur'an passage the teacher set (USYD-768): its label, the surah and
/// ayat, and Open passage. The passage opens in a sheet with ayah slots
/// only: the text waits for the approved source behind `quran_source_v1`
/// (O-06), and the app never shows or invents it.
class _QuranCard extends StatelessWidget {
  const _QuranCard({
    required this.message,
    required this.passage,
    required this.onOpen,
  });

  final ChatMessage message;
  final QuranBody passage;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final t = context.type;
    final m = message;
    final mine = m.mine;
    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s8,
        children: [
          _CardHeader(
            icon: UsaydIcons.bookOpenText,
            label: context.l10n.chatKind('quran'),
            mine: mine,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: UsaydSpace.s2,
            children: [
              if (m.text.isNotEmpty)
                Text(
                  m.text,
                  textDirection: ThreadRules.isRtl(m.text) ?? context.isRtl
                      ? TextDirection.rtl
                      : TextDirection.ltr,
                  style: t.title.copyWith(color: mine ? c.txOnBrand : c.tx),
                ),
              Text(
                _ayahRange(context, passage),
                style: t.caption.copyWith(color: mine ? c.txOnBrand2 : c.tx3),
              ),
            ],
          ),
          _CardButton(
            icon: UsaydIcons.bookOpen,
            label: context.l10n.chatOpenPassage,
            mine: mine,
            onTap: onOpen,
          ),
        ],
      ),
    );
  }
}

/// “Surah 1 · ayat 1–7”, in the UI's digits.
String _ayahRange(BuildContext context, QuranBody p) {
  final digits = context.fmt.digits;
  return context.l10n.chatAyahRange(
    digits('${p.surah}'),
    digits('${p.fromAyah}'),
    digits('${p.toAyah}'),
  );
}

/// The passage of [m] in a sheet: placeholders, never the ayah text.
Future<void> _showPassage(BuildContext context, ChatMessage m) {
  final passage = m.body;
  if (passage is! QuranBody) return Future.value();
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (sheet) => _PassageSheet(message: m, passage: passage),
  );
}

class _PassageSheet extends StatelessWidget {
  const _PassageSheet({required this.message, required this.passage});

  final ChatMessage message;
  final QuranBody passage;

  @override
  Widget build(BuildContext context) {
    final p = passage;
    final last = p.toAyah.clamp(p.fromAyah, p.fromAyah + _mostAyat - 1);
    final label = message.text.isNotEmpty
        ? message.text
        : _ayahRange(context, p);
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.85,
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsetsDirectional.fromSTEB(
            UsaydSpace.gutter,
            0,
            UsaydSpace.gutter,
            UsaydSpace.s20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: UsaydSpace.s12,
            children: [
              Semantics(
                header: true,
                child: Text(
                  context.l10n.chatKind('quran'),
                  style: context.type.h3,
                ),
              ),
              QuranReaderPlaceholder(
                surahName: label,
                ayahNumbers: [for (var a = p.fromAyah; a <= last; a++) a],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A lesson summary (USYD-768): the summary under its kind. Opening the
/// lesson's report waits for a learner report screen (docs/CHAT.md).
class _LessonCard extends StatelessWidget {
  const _LessonCard({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final m = message;
    final mine = m.mine;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: BorderDirectional(
          start: BorderSide(color: mine ? c.lamp : c.txBrand, width: 3),
        ),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.only(start: UsaydSpace.s10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s6,
          children: [
            _CardHeader(
              icon: UsaydIcons.notebookPen,
              label: context.l10n.chatKind('lesson'),
              mine: mine,
            ),
            if (m.text.isNotEmpty)
              Text(
                m.text,
                textDirection: ThreadRules.isRtl(m.text) ?? context.isRtl
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                style: context.type.body.copyWith(
                  color: mine ? c.txOnBrand : c.tx,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
