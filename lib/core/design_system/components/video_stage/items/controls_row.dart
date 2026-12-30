part of '../video_stage.dart';

class _ControlsRow extends StatelessWidget {
  const _ControlsRow({required this.stage});

  final VideoStage stage;

  @override
  Widget build(BuildContext context) {
    final c = context.tokens;
    final l10n = context.l10n;
    return Container(
      padding: const EdgeInsets.all(UsaydSpace.s12),
      decoration: BoxDecoration(
        color: c.bgRaised,
        border: Border.all(color: c.line),
        borderRadius: BorderRadius.circular(UsaydRadius.md),
      ),
      child: Wrap(
        alignment: WrapAlignment.center,
        spacing: UsaydSpace.s10,
        runSpacing: UsaydSpace.s10,
        children: [
          _ControlButton(
            icon: stage.micOn ? UsaydIcons.mic : UsaydIcons.micOff,
            label: l10n.classroomUnmute,
            toggled: stage.micOn,
            onPressed: stage.onToggleMic,
          ),
          _ControlButton(
            icon: stage.cameraOn ? UsaydIcons.video : UsaydIcons.videoOff,
            label: l10n.classroomCamera,
            toggled: stage.cameraOn,
            onPressed: stage.onToggleCamera,
          ),
          _ControlButton(
            icon: UsaydIcons.bookOpen,
            label: l10n.classroomReader,
            onPressed: stage.onOpenReader,
          ),
          if (stage.onToggleHand case final toggleHand?)
            _ControlButton(
              icon: UsaydIcons.hand,
              label: l10n.classroomRaiseHand,
              toggled: stage.handRaised,
              onPressed: toggleHand,
            ),
          _LeaveButton(
            label: stage.leaveLabel ?? l10n.classroomLeave,
            onPressed: stage.onLeave,
          ),
        ],
      ),
    );
  }
}
