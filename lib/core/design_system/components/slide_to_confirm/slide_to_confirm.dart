import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../foundation/surface_tone.dart';
import '../../foundation/usayd_icon.dart';
import '../../foundation/usayd_icons.dart';
import '../../tokens/token_context.dart';
import '../../tokens/usayd_colors.dart';
import '../../tokens/usayd_motion.dart';
import '../../tokens/usayd_spacing.dart';
import 'slide_confirm_machine.dart';

part 'items/slide_chevrons.dart';
part 'items/slide_colors.dart';
part 'items/slide_thumb.dart';
part 'items/slide_track.dart';

/// Track colour (`.u-slide`, `.u-slide.lamp`, `.u-slide.night`).
enum SlideToConfirmTone { primary, lamp, night }

/// Slide to confirm — important or irreversible actions only.
///
/// Drag past 90 % to confirm; or tap / Enter / Space once to arm and again
/// within 5 s. [onConfirm] runs once (idempotent); a thrown error returns
/// the control to start and is announced.
class SlideToConfirm extends StatefulWidget {
  const SlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
    this.tone = SlideToConfirmTone.primary,
    this.disabledReason,
  });

  final String label;
  final Future<void> Function() onConfirm;
  final SlideToConfirmTone tone;

  /// When set the control is disabled and the reason is shown and read.
  final String? disabledReason;

  @override
  State<SlideToConfirm> createState() => _SlideToConfirmState();
}

class _SlideToConfirmState extends State<SlideToConfirm> {
  final _machine = SlideConfirmMachine();
  Timer? _armTimer;
  final _focus = FocusNode(debugLabel: 'SlideToConfirm');
  double _travel = 1;

  @override
  void dispose() {
    _armTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _announce(String message) {
    unawaited(
      SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      ),
    );
  }

  void _activate() {
    if (widget.disabledReason != null || !_machine.acceptsInput) return;
    final confirms = _machine.activate();
    setState(() {});
    if (confirms) {
      unawaited(_run());
      return;
    }
    _announce(context.l10n.slideArmed);
    _armTimer?.cancel();
    _armTimer = Timer(SlideConfirmMachine.armWindow, _disarm);
  }

  void _disarm() {
    if (!mounted || !_machine.isArmed) return;
    _armTimer?.cancel();
    setState(_machine.disarm);
  }

  void _onDragStart(DragStartDetails _) {
    if (widget.disabledReason != null) return;
    _armTimer?.cancel();
    setState(_machine.dragStart);
  }

  void _onDragUpdate(DragUpdateDetails d) {
    final delta = (d.primaryDelta ?? 0) * (context.isRtl ? -1 : 1);
    setState(() => _machine.dragUpdate(_machine.progress + delta / _travel));
  }

  void _onDragEnd(DragEndDetails _) {
    final confirms = _machine.dragEnd();
    setState(() {});
    if (confirms) unawaited(_run());
  }

  Future<void> _run() async {
    _armTimer?.cancel();
    final l10n = context.l10n;
    _announce(l10n.slideConfirmed);
    try {
      await widget.onConfirm();
      if (mounted) setState(_machine.succeed);
    } catch (_) {
      if (!mounted) return;
      setState(_machine.fail);
      _announce(l10n.stateErrorTitle);
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.enter || key == LogicalKeyboardKey.space) {
      _activate();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.escape && _machine.isArmed) {
      _disarm();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final phase = _machine.phase;
    final label = switch (phase) {
      SlidePhase.armed => l10n.slideArmed,
      SlidePhase.confirming || SlidePhase.done => l10n.slideConfirmed,
      _ => widget.label,
    };
    final disabled = widget.disabledReason != null;
    final track = _SlideTrack(
      tone: widget.tone,
      label: label,
      phase: phase,
      progress: _machine.progress,
      disabled: disabled,
      onTravel: (travel) => _travel = travel,
    );
    return Semantics(
      button: true,
      enabled: !disabled,
      label: label,
      hint: widget.disabledReason ?? l10n.slideHint,
      onTap: disabled ? null : _activate,
      excludeSemantics: true,
      child: Focus(
        focusNode: _focus,
        onKeyEvent: _onKey,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            _focus.requestFocus();
            _activate();
          },
          onHorizontalDragStart: _onDragStart,
          onHorizontalDragUpdate: _onDragUpdate,
          onHorizontalDragEnd: _onDragEnd,
          onHorizontalDragCancel: () => setState(_machine.dragCancel),
          child: track,
        ),
      ),
    );
  }
}
