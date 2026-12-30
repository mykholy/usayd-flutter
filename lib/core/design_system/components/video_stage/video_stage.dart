import 'package:material_ui/material_ui.dart';
import '../../foundation/usayd_icons.dart';

import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_spacing.dart';
import '../status_chip/status_chip.dart';

part 'items/video_tile.dart';
part 'items/control_button.dart';
part 'items/leave_button.dart';
part 'items/controls_row.dart';

/// Connection state shown on the stage (provider-agnostic, O-03).
enum VideoConnection { connecting, connected, reconnecting, interrupted }

/// Classroom stage: teacher tile, self tile, provider chip, connection chip
/// and the control row (Unmute, Camera, Reader, Raise hand, Leave lesson).
/// Rendering only — media comes from a `ClassroomProvider` adapter.
class VideoStage extends StatelessWidget {
  const VideoStage({
    super.key,
    required this.micOn,
    required this.cameraOn,
    required this.handRaised,
    required this.onToggleMic,
    required this.onToggleCamera,
    required this.onOpenReader,
    required this.onToggleHand,
    required this.onLeave,
    this.providerLabel,
    this.connection = VideoConnection.connected,
    this.compact = false,
    this.mainLabel,
    this.leaveLabel,
    this.qualityLabel,
  });

  final bool micOn;
  final bool cameraOn;
  final bool handRaised;
  final VoidCallback onToggleMic;
  final VoidCallback onToggleCamera;
  final VoidCallback onOpenReader;

  /// Null hides the control (the teacher has no hand to raise).
  final VoidCallback? onToggleHand;
  final VoidCallback onLeave;
  final String? providerLabel;
  final VideoConnection connection;

  /// Landscape split: smaller stage.
  final bool compact;

  /// Who the large tile shows; the teacher when null.
  final String? mainLabel;

  /// The red button; “Leave lesson” when null.
  final String? leaveLabel;

  /// Shown while connected, when the provider reports a quality.
  final String? qualityLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final status = switch (connection) {
      VideoConnection.connecting => l10n.classroomConnecting,
      VideoConnection.reconnecting => l10n.classroomReconnecting,
      VideoConnection.interrupted => l10n.classroomConnectionLost,
      VideoConnection.connected => null,
    };
    final quality = qualityLabel;
    final provider = providerLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: UsaydSpace.s12,
      children: [
        Semantics(
          label: l10n.classroomVideoArea,
          image: true,
          child: AspectRatio(
            aspectRatio: compact ? 16 / 9 : 4 / 3,
            child: Container(
              padding: const EdgeInsets.all(UsaydSpace.s12),
              decoration: BoxDecoration(
                color: UsaydPalette.videoStage,
                borderRadius: BorderRadius.circular(UsaydRadius.md),
                boxShadow: context.tokens.sh2,
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _VideoTile(
                      label: mainLabel ?? l10n.classroomTeacherVideo,
                    ),
                  ),
                  PositionedDirectional(
                    end: UsaydSpace.s8,
                    bottom: UsaydSpace.s8,
                    width: 96,
                    height: 72,
                    child: _VideoTile(label: l10n.classroomYou, small: true),
                  ),
                  PositionedDirectional(
                    start: UsaydSpace.s8,
                    top: UsaydSpace.s8,
                    child: Wrap(
                      spacing: UsaydSpace.s6,
                      children: [
                        if (provider != null)
                          StatusChip(label: provider, onNight: true),
                        if (status == null && quality != null)
                          StatusChip(label: quality, onNight: true),
                        if (status != null)
                          StatusChip(
                            label: status,
                            tone: ChipTone.warn,
                            icon: UsaydIcons.wifiOff,
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        _ControlsRow(stage: this),
      ],
    );
  }
}
