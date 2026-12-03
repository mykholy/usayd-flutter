part of '../classroom_screen.dart';

/// Reader bottom sheet — placeholder only, never Quran text (O-06).
class _ReaderSheet extends StatelessWidget {
  const _ReaderSheet({required this.session});

  final ClassroomSession session;

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        UsaydSpace.gutter,
        0,
        UsaydSpace.gutter,
        UsaydSpace.s20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: UsaydSpace.s12,
        children: [
          Semantics(
            header: true,
            child: Text(context.l10n.classroomReader, style: context.type.h3),
          ),
          QuranReaderPlaceholder(
            surahName: context.loc(session.readerSurah),
            ayahNumbers: session.readerAyahs,
          ),
        ],
      ),
    ),
  );
}
