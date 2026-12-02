part of '../classroom_screen.dart';

class _ClassroomStage extends StatelessWidget {
  const _ClassroomStage({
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
    return BlocBuilder<
      GenericCubit<ClassroomControls>,
      GenericCubitState<ClassroomControls>
    >(
      bloc: viewModel.controls,
      builder: (context, state) {
        final c = state.data;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: UsaydSpace.s12,
          children: [
            if (c.resumedAfterCall)
              InlineAlert(
                tone: AlertTone.warn,
                title: l10n.classroomCallTitle,
                body: l10n.classroomCallBody,
              ),
            VideoStage(
              micOn: c.micOn,
              cameraOn: c.cameraOn,
              handRaised: c.handRaised,
              providerLabel: session.join.provider.name,
              compact:
                  MediaQuery.orientationOf(context) == Orientation.landscape,
              onToggleMic: viewModel.toggleMic,
              onToggleCamera: viewModel.toggleCamera,
              onToggleHand: viewModel.toggleHand,
              onLeave: onLeave,
              onOpenReader: () => showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                builder: (_) => _ReaderSheet(session: session),
              ),
            ),
          ],
        );
      },
    );
  }
}
