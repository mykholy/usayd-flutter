part of '../classroom_screen.dart';

/// Alert after a call, stage + controls, and the reader. Landscape puts the
/// video on the start side and the reader beside it.
class _ClassroomBody extends StatelessWidget {
  const _ClassroomBody({
    required this.session,
    required this.viewModel,
    required this.onLeave,
  });

  final ClassroomSession session;
  final ClassroomViewModel viewModel;
  final VoidCallback onLeave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final reader = QuranReaderPlaceholder(
      surahName: context.loc(session.readerSurah),
      ayahNumbers: session.readerAyahs,
      highlighted: session.readerAyahs.isEmpty
          ? null
          : session.readerAyahs.first,
    );
    final stage = _ClassroomStage(
      session: session,
      viewModel: viewModel,
      onLeave: onLeave,
    );
    final landscape =
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final consent = InlineAlert(
      tone: AlertTone.lock,
      title: l10n.classroomConsentOff,
    );
    if (landscape) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: UsaydSpace.s16,
        children: [
          Expanded(child: stage),
          Expanded(
            child: Column(spacing: UsaydSpace.s12, children: [reader, consent]),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s16,
      children: [
        stage,
        UsaydCard(
          title: l10n.classroomReader,
          icon: UsaydIcons.bookOpen,
          child: reader,
        ),
        consent,
      ],
    );
  }
}
